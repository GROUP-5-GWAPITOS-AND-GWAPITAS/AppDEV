import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'job_details_screen.dart';

class BrowseJobsScreen extends StatefulWidget {
  const BrowseJobsScreen({super.key});

  @override
  State<BrowseJobsScreen> createState() => _BrowseJobsScreenState();
}

class _BrowseJobsScreenState extends State<BrowseJobsScreen> {
  List<dynamic> jobs = [];
  bool isLoading = true;
  final Set<String> _applyingIds = {};
  final Set<String> _appliedIds = {};

  @override
  void initState() {
    super.initState();
    fetchAllJobs();
  }

  Future<void> fetchAllJobs() async {
    setState(() => isLoading = true);
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/jobs?status=open'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          jobs = decoded
              .where((j) =>
                  (j['status']?.toString().trim().toLowerCase() ?? '') == 'open')
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to load jobs (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _applyToJob(String jobId) async {
    if (jobId.isEmpty || _applyingIds.contains(jobId) || _appliedIds.contains(jobId)) {
      return;
    }
    final auth = context.read<AuthProvider>();
    final workerId = auth.workerProfileId ?? auth.userId ?? '';
    if (workerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in as a worker to apply.'),
          backgroundColor: errorColor,
        ),
      );
      return;
    }

    setState(() => _applyingIds.add(jobId));
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/jobs/$jobId/apply'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({'workerId': workerId}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        setState(() => _appliedIds.add(jobId));
        showSuccessSnackBar(context, 'Application submitted!');
      } else {
        String err = 'Could not submit application.';
        try {
          final body = jsonDecode(response.body);
          if (body['error'] != null) err = body['error'].toString();
        } catch (_) {}
        if (err.toLowerCase().contains('already')) {
          setState(() => _appliedIds.add(jobId));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: warningColor),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _applyingIds.remove(jobId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: primaryNavy,
        iconTheme: const IconThemeData(color: surfaceWhite),
        title: const Text(
          "Browse Available Jobs",
          style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: "Refresh jobs",
            icon: const Icon(Icons.refresh_rounded, color: surfaceWhite),
            onPressed: fetchAllJobs,
          ),
        ],
      ),
      body: ResponsiveConstrainedBody(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: accentOrange))
            : RefreshIndicator(
                onRefresh: fetchAllJobs,
                child: jobs.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          EmptyStateWidget(
                            icon: Icons.work_off_outlined,
                            title: "No approved jobs available right now. Check back later!",
                            subtitle:
                                "Once an admin approves posted jobs, they will appear here.",
                            actionLabel: "Refresh",
                            actionIcon: Icons.refresh_rounded,
                            onAction: fetchAllJobs,
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) {
                          final job = Map<String, dynamic>.from(jobs[index] as Map);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            color: surfaceWhite,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: outlineVariant),
                            ),
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => JobDetailsScreen(job: job),
                                ),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      job['title']?.toString() ?? 'Unknown Job',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: primaryNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Client: ${job['clientId'] is Map ? (job['clientId']['name'] ?? 'Unknown') : 'Unknown'}",
                                      style: const TextStyle(color: onSurfaceVariant),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Location: ${job['location'] ?? 'N/A'}",
                                      style: const TextStyle(color: onSurfaceVariant),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      children: (job['requiredSkills'] as List? ?? [])
                                          .map(
                                            (skill) => Chip(
                                              label: Text(
                                                skill.toString(),
                                                style: const TextStyle(fontSize: 11),
                                              ),
                                              backgroundColor: primaryContainer,
                                              side: BorderSide.none,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: successContainer,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            job['budget']?.toString().isNotEmpty == true
                                                ? "\$${job['budget']}"
                                                : "\$45/hr (Est.)",
                                            style: const TextStyle(
                                              color: onSuccessContainer,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Builder(
                                          builder: (_) {
                                            final jobId =
                                                (job['_id'] ?? job['id'] ?? '')
                                                    .toString();
                                            final isApplying =
                                                _applyingIds.contains(jobId);
                                            final isApplied =
                                                _appliedIds.contains(jobId);
                                            return ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: isApplied
                                                    ? successGreen
                                                    : primaryNavy,
                                                disabledBackgroundColor:
                                                    isApplied
                                                        ? successGreen
                                                        : primaryNavy
                                                            .withOpacity(0.7),
                                                foregroundColor: surfaceWhite,
                                                disabledForegroundColor:
                                                    surfaceWhite,
                                              ),
                                              onPressed: (isApplying || isApplied)
                                                  ? null
                                                  : () => _applyToJob(jobId),
                                              child: isApplying
                                                  ? const SizedBox(
                                                      width: 16,
                                                      height: 16,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: surfaceWhite,
                                                      ),
                                                    )
                                                  : Text(
                                                      isApplied
                                                          ? "Applied"
                                                          : "Apply Now",
                                                    ),
                                            );
                                          },
                                        )
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
