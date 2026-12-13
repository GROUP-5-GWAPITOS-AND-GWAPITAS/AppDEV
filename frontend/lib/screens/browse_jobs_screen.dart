import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../core/api_helper.dart';
import '../core/theme.dart';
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

  @override
  void initState() {
    super.initState();
    fetchAllJobs();
  }

  Future<void> fetchAllJobs() async {
    setState(() => isLoading = true);
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/worker/all-jobs'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          jobs = jsonDecode(response.body) as List<dynamic>;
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
                            title: "No jobs available right now.",
                            subtitle:
                                "Check back soon or pull down to refresh open jobs.",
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
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: primaryNavy,
                                            foregroundColor: surfaceWhite,
                                          ),
                                          onPressed: () {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "Applied! (Feature coming soon)",
                                                ),
                                              ),
                                            );
                                          },
                                          child: const Text("Apply Now"),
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
