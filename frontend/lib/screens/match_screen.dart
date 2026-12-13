import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import '../widgets/worker_card.dart';
import 'job_details_screen.dart';
import 'post_job_screen.dart';

class MatchScreen extends StatefulWidget {
  final String? jobId;
  final Map<String, dynamic>? job;

  const MatchScreen({super.key, this.jobId, this.job});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  List<dynamic> workers = [];
  bool isLoading = true;
  final Set<String> _shortlistingIds = {};

  Map<String, dynamic> get _effectiveJob =>
      widget.job ??
      {
        if (widget.jobId != null) '_id': widget.jobId,
        'title': 'Site Construction Supervisor',
        'description':
            'Looking for a reliable tradesperson for site supervision and repair work.',
        'budget': '\$45/hr',
        'location': 'Cagayan de Oro',
        'status': 'Finding pros...',
      };

  @override
  void initState() {
    super.initState();
    fetchWorkers();
  }

  Future<void> fetchWorkers() async {
    setState(() => isLoading = true);
    try {
      String url = '$apiBaseUrl/api/workers';
      if (widget.jobId != null && widget.jobId!.isNotEmpty) {
        url += '?jobId=${widget.jobId}';
      }
      final response = await http.get(Uri.parse(url)).timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          workers = jsonDecode(response.body) as List<dynamic>;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch workers (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> shortlistWorker(String workerId) async {
    if (_shortlistingIds.contains(workerId)) return;
    final auth = context.read<AuthProvider>();

    setState(() => _shortlistingIds.add(workerId));
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/workers/shortlist'),
            headers: {
              "Content-Type": "application/json",
              if (auth.token != null) "Authorization": "Bearer ${auth.token}",
            },
            body: jsonEncode({
              "workerId": workerId,
              if (widget.jobId != null) "jobId": widget.jobId,
              if (auth.userId != null) "clientId": auth.userId,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          for (final worker in workers) {
            if ((worker['_id'] ?? worker['id'])?.toString() == workerId) {
              worker['shortlisted'] = true;
            }
          }
        });
        showSuccessSnackBar(context, "Worker shortlisted!");
      } else {
        String errMsg = "Unable to shortlist worker.";
        try {
          final body = jsonDecode(response.body);
          if (body['error'] != null) errMsg = body['error'].toString();
        } catch (_) {}

        if (errMsg.toLowerCase().contains('already')) {
          setState(() {
            for (final worker in workers) {
              if ((worker['_id'] ?? worker['id'])?.toString() == workerId) {
                worker['shortlisted'] = true;
              }
            }
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errMsg), backgroundColor: warningColor),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    } finally {
      if (mounted) {
        setState(() => _shortlistingIds.remove(workerId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = _effectiveJob;
    final jobTitle = job['title']?.toString() ?? 'Site Construction Supervisor';
    final budgetRaw = job['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty) ? budgetRaw : '\$45/hr';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';

    return Scaffold(
      backgroundColor: desktopOuterGrey,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: accentOrange))
              : RefreshIndicator(
                  onRefresh: fetchWorkers,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            if (Navigator.canPop(context))
                              IconButton(
                                icon: const Icon(Icons.arrow_back, size: 28, color: primaryNavy),
                                onPressed: () => Navigator.pop(context),
                              )
                            else
                              const SizedBox(width: 8),
                            const SizedBox(width: 8),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: primaryNavy,
                                ),
                                children: [
                                  TextSpan(text: "WORK "),
                                  TextSpan(
                                    text: "| ",
                                    style: TextStyle(color: accentOrange),
                                  ),
                                  TextSpan(text: "MATCH"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Clickable Job Header Card -> Navigates to JobDetailsScreen
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => JobDetailsScreen(job: job),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: primaryNavy,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const CircleAvatar(
                                      backgroundColor: surfaceWhite,
                                      child: Icon(Icons.work, color: primaryNavy),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: surfaceWhite.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "Job Details",
                                            style: TextStyle(
                                              color: surfaceWhite,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.chevron_right,
                                            color: surfaceWhite,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  jobTitle,
                                  style: const TextStyle(
                                    color: surfaceWhite,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: successGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        budget,
                                        style: const TextStyle(
                                          color: surfaceWhite,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.white70,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        location,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: workers.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                children: [
                                  EmptyStateWidget(
                                    icon: Icons.engineering_outlined,
                                    title: "No matched pros found",
                                    subtitle:
                                        "There are no workers matched right now. Post a job or refresh to check again.",
                                    actionLabel: "Post a Job",
                                    actionIcon: Icons.add_rounded,
                                    onAction: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const PostJobScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                itemCount: workers.length,
                                itemBuilder: (context, index) {
                                  final worker = Map<String, dynamic>.from(
                                    workers[index] as Map,
                                  );
                                  final workerId =
                                      (worker['_id'] ?? worker['id'] ?? '')
                                          .toString();
                                  return WorkerCard(
                                    worker: worker,
                                    isShortlisting:
                                        _shortlistingIds.contains(workerId),
                                    onShortlist: () => shortlistWorker(workerId),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
