import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  List<dynamic> applications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchApplications();
  }

  Future<void> fetchApplications() async {
    setState(() => isLoading = true);
    final userId = context.read<AuthProvider>().userId;

    if (userId == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/client/applications/$userId'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (res.statusCode == 200) {
        setState(() {
          applications = jsonDecode(res.body) as List<dynamic>;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch applications (${res.statusCode})'),
        );
      }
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
        fetchApplications();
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
                onRefresh: fetchApplications,
                child: applications.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          EmptyStateWidget(
                            icon: Icons.assignment_outlined,
                            title: "No applications from workers yet.",
                            subtitle:
                                "Once workers apply to your jobs, they will appear here.",
                            actionLabel: "Refresh",
                            actionIcon: Icons.refresh_rounded,
                            onAction: fetchApplications,
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: applications.length,
                        itemBuilder: (context, index) {
                          final app = applications[index];
                          final job = app['jobId'];
                          final worker = app['workerId'];
                          final workerName =
                              worker?['userId']?['name'] ?? 'Unknown Worker';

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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                              onPressed: () =>
                                                  respondToApplication(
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
                                              onPressed: () =>
                                                  respondToApplication(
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
                        },
                      ),
              ),
      ),
    );
  }
}
