import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'browse_jobs_screen.dart';
import 'chat_placeholder_screen.dart';
import 'job_details_screen.dart';
import 'worker_profile_setup.dart';

class WorkerDashboard extends StatefulWidget {
  const WorkerDashboard({super.key});

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {
  List<dynamic> offers = [];
  List<dynamic> shortlistedJobs = [];
  bool isLoadingOffers = true;
  bool isLoadingMatches = true;
  String _selectedOfferStatus = 'pending';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    await Future.wait([
      fetchShortlistedMatches(),
      fetchOffers(),
    ]);
  }

  Future<void> fetchShortlistedMatches() async {
    setState(() => isLoadingMatches = true);
    final auth = context.read<AuthProvider>();
    final workerId = auth.workerProfileId ?? auth.userId;

    if (workerId == null || workerId.isEmpty) {
      setState(() => isLoadingMatches = false);
      return;
    }

    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/workers/matches/$workerId'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          shortlistedJobs = decoded is List ? decoded : [];
          isLoadingMatches = false;
        });
      } else {
        setState(() => isLoadingMatches = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingMatches = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> fetchOffers() async {
    setState(() => isLoadingOffers = true);
    final workerId = context.read<AuthProvider>().workerProfileId;

    if (workerId == null || workerId.isEmpty) {
      setState(() => isLoadingOffers = false);
      return;
    }

    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/worker/offers/$workerId'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          offers = jsonDecode(response.body) as List<dynamic>;
          isLoadingOffers = false;
        });
      } else {
        setState(() => isLoadingOffers = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch offers (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingOffers = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> respondToOffer(String offerId, String status) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/worker/offers/$offerId/respond'),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"status": status}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        showSuccessSnackBar(context, "Offer $status!");
        fetchOffers();
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to respond (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredOffers =
        offers.where((offer) => offer['status'] == _selectedOfferStatus).toList();

    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: primaryNavy,
        title: const Text(
          'Worker Dashboard',
          style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit Worker Profile',
            icon: const Icon(Icons.edit, color: surfaceWhite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkerProfileSetup(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: surfaceWhite),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentOrange,
        foregroundColor: primaryNavy,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BrowseJobsScreen()),
          );
        },
        icon: const Icon(Icons.search),
        label: const Text(
          "Browse Jobs",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Section 1: Shortlisted Jobs (GET /api/workers/matches/:workerId)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shortlisted Jobs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentOrangeSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${shortlistedJobs.length} matched',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: accentOrangeText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (isLoadingMatches)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: CircularProgressIndicator(color: accentOrange),
                  ),
                )
              else if (shortlistedJobs.isEmpty)
                EmptyStateWidget(
                  icon: Icons.bookmark_border_rounded,
                  title: "No shortlisted jobs yet.",
                  subtitle:
                      "When clients shortlist you for a job, it will appear here.",
                  actionLabel: "Browse Jobs",
                  actionIcon: Icons.search_rounded,
                  onAction: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BrowseJobsScreen()),
                    );
                  },
                )
              else
                ...shortlistedJobs.map((item) {
                  final rawMap = Map<String, dynamic>.from(item as Map);
                  final jobMap = rawMap['jobId'] is Map
                      ? Map<String, dynamic>.from(rawMap['jobId'] as Map)
                      : rawMap;
                  return _buildShortlistedJobCard(jobMap);
                }),

              const SizedBox(height: 32),

              // Section 2: Direct Offers
              const Text(
                'Job Offers',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryNavy,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['pending', 'accepted', 'rejected'].map((status) {
                  final isSelected = _selectedOfferStatus == status;
                  final label =
                      '${status[0].toUpperCase()}${status.substring(1)}';
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: primaryNavy,
                    backgroundColor: surfaceWhite,
                    labelStyle: TextStyle(
                      color: isSelected ? surfaceWhite : primaryNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected ? primaryNavy : outlineVariant,
                      ),
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedOfferStatus = status);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              if (isLoadingOffers)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: CircularProgressIndicator(color: accentOrange),
                  ),
                )
              else if (filteredOffers.isEmpty)
                EmptyStateWidget(
                  icon: Icons.work_outline_rounded,
                  title: "No $_selectedOfferStatus jobs yet.",
                  subtitle:
                      "Check back later or browse available jobs to apply.",
                  actionLabel: "Browse Jobs",
                  actionIcon: Icons.search_rounded,
                  onAction: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BrowseJobsScreen()),
                    );
                  },
                )
              else
                ...filteredOffers.map(
                  (offer) => _buildOfferCard(
                    offer,
                    showActions: _selectedOfferStatus == 'pending',
                  ),
                ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShortlistedJobCard(Map<String, dynamic> job) {
    final title = job['title']?.toString() ?? 'Shortlisted Job';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';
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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
        ),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: successContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.bookmark_added_rounded, color: successGreen),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            location,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          budget,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: successGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(dynamic offer, {required bool showActions}) {
    final job = offer['jobId'] ?? {};
    final client = offer['clientId'] ?? {};

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: surfaceWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    job['title']?.toString() ?? 'Unknown Job',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.message, color: primaryNavy),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChatPlaceholderScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Client: ${client['name'] ?? 'Unknown'}',
              style: const TextStyle(color: onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    job['location']?.toString() ?? 'Unknown Location',
                    style: const TextStyle(color: onSurfaceVariant),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: successContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    job['budget']?.toString().isNotEmpty == true
                        ? '\$${job['budget']}'
                        : '\$45/hr',
                    style: const TextStyle(
                      color: onSuccessContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (showActions) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: errorColor),
                        foregroundColor: errorColor,
                      ),
                      onPressed: () => respondToOffer(offer['_id'], 'rejected'),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: successGreen,
                        foregroundColor: surfaceWhite,
                      ),
                      onPressed: () => respondToOffer(offer['_id'], 'accepted'),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
