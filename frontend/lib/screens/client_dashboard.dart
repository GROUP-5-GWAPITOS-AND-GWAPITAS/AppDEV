import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'job_details_screen.dart';
import 'post_job_screen.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  List<Map<String, dynamic>> postedJobs = [];
  List<dynamic> applications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => isLoading = true);
    final userId = context.read<AuthProvider>().userId;

    if (userId == null || userId.isEmpty) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final results = await Future.wait([
        http
            .get(Uri.parse('$apiBaseUrl/api/jobs?clientId=${Uri.encodeComponent(userId)}'))
            .timeout(apiTimeout),
        http
            .get(Uri.parse('$apiBaseUrl/api/client/applications/$userId'))
            .timeout(apiTimeout),
      ]);

      if (!mounted) return;

      final jobsRes = results[0];
      final appsRes = results[1];

      if (jobsRes.statusCode == 200) {
        final decodedJobs = jsonDecode(jobsRes.body) as List<dynamic>;
        postedJobs = decodedJobs
            .map((j) => Map<String, dynamic>.from(j as Map))
            .where((j) => (j['status']?.toString().toLowerCase() ?? '') != 'cancelled')
            .toList();
      }

      if (appsRes.statusCode == 200) {
        applications = jsonDecode(appsRes.body) as List<dynamic>;
      } else if (jobsRes.statusCode != 200) {
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch dashboard data (${appsRes.statusCode})'),
        );
      }

      setState(() => isLoading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> respondToApplication(String appId, String status) async {
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/worker/offers/$appId/respond'),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"status": status}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (res.statusCode == 200) {
        showSuccessSnackBar(context, "Application $status.");
        _fetchDashboardData();
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to update application (${res.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    }
  }

  Widget _buildPostedJobCard(Map<String, dynamic> job) {
    final title = job['title']?.toString() ?? 'Repair Job';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';
    final status = job['status']?.toString() ?? 'pending_admin';
    final budgetRaw = job['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty)
        ? (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw')
        : 'Negotiable';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: surfaceWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
          );
          _fetchDashboardData();
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.handyman_outlined, color: primaryNavy),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$location • $budget",
                      style: const TextStyle(
                        fontSize: 12,
                        color: onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              JobStatusBadge(status: status, fontSize: 11),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplicationCard(dynamic app) {
    final job = app['jobId'];
    final worker = app['workerId'];
    final workerName = worker?['userId']?['name'] ?? 'Unknown Worker';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: surfaceWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$workerName applied for:",
              style: const TextStyle(
                color: onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            Text(
              job?['title'] ?? 'Unknown Job',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: primaryNavy,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Status: ${app['status']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (app['status'] == 'pending')
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => respondToApplication(
                          app['_id'],
                          'rejected',
                        ),
                        child: const Text(
                          "Reject",
                          style: TextStyle(color: errorColor),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: successGreen,
                          foregroundColor: surfaceWhite,
                        ),
                        onPressed: () => respondToApplication(
                          app['_id'],
                          'accepted',
                        ),
                        child: const Text("Accept"),
                      ),
                    ],
                  )
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        title: const Text(
          "Client Dashboard",
          style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryNavy,
        iconTheme: const IconThemeData(color: surfaceWhite),
      ),
      body: ResponsiveConstrainedBody(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: accentOrange))
            : RefreshIndicator(
                onRefresh: _fetchDashboardData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "My Posted Jobs",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryNavy,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PostJobScreen(),
                              ),
                            );
                            _fetchDashboardData();
                          },
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text("Post Job"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryNavy,
                            foregroundColor: surfaceWhite,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (postedJobs.isEmpty)
                      EmptyStateWidget(
                        icon: Icons.work_outline_rounded,
                        title: "No jobs posted yet",
                        subtitle:
                            "Post a repair job and an admin will review it before publishing to local pros.",
                        actionLabel: "Post a Repair Job",
                        actionIcon: Icons.add_circle_outline_rounded,
                        onAction: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PostJobScreen(),
                            ),
                          );
                          _fetchDashboardData();
                        },
                      )
                    else
                      ...postedJobs.map(_buildPostedJobCard),
                    const SizedBox(height: 24),
                    const Text(
                      "Worker Applications",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (applications.isEmpty)
                      EmptyStateWidget(
                        icon: Icons.assignment_outlined,
                        title: "No applications from workers yet.",
                        subtitle:
                            "Once workers apply to your jobs, they will appear here.",
                        actionLabel: "Refresh",
                        actionIcon: Icons.refresh_rounded,
                        onAction: _fetchDashboardData,
                      )
                    else
                      ...applications.map(_buildApplicationCard),
                  ],
                ),
              ),
      ),
    );
  }
}
