import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'browse_jobs_screen.dart';
import 'direct_message_screen.dart';
import 'job_details_screen.dart';
import 'worker_profile_setup.dart';

class WorkerDashboard extends StatefulWidget {
  const WorkerDashboard({super.key});

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<dynamic> applications = [];
  List<dynamic> shortlistedJobs = [];
  List<dynamic> offers = [];

  bool isLoadingApplications = true;
  bool isLoadingMatches = true;
  bool isLoadingOffers = true;
  String _selectedOfferStatus = 'pending';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    await Future.wait([
      fetchApplications(),
      fetchShortlistedMatches(),
      fetchOffers(),
    ]);
  }

  Future<void> fetchApplications() async {
    setState(() => isLoadingApplications = true);
    final auth = context.read<AuthProvider>();
    final workerId = auth.workerProfileId ?? auth.userId;

    if (workerId == null || workerId.isEmpty) {
      setState(() => isLoadingApplications = false);
      return;
    }

    try {
      final response = await http
          .get(
            Uri.parse('$apiBaseUrl/api/workers/$workerId/applications'),
            headers: {
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          applications = decoded is List ? decoded : [];
          isLoadingApplications = false;
        });
      } else {
        setState(() => isLoadingApplications = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingApplications = false);
      showApiErrorSnackBar(context, e);
    }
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
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: primaryNavy,
        foregroundColor: surfaceWhite,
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: SkillShareColors.brandCoral,
          indicatorWeight: 3,
          labelColor: surfaceWhite,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'My Applications'),
            Tab(text: 'Shortlisted'),
            Tab(text: 'Job Offers'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SkillShareColors.brandCoral,
        foregroundColor: surfaceWhite,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const BrowseJobsScreen()),
          );
          fetchApplications();
        },
        icon: const Icon(Icons.search),
        label: const Text(
          "Browse Jobs",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildApplicationsTab(),
            _buildShortlistedTab(),
            _buildOffersTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationsTab() {
    return RefreshIndicator(
      onRefresh: fetchApplications,
      color: SkillShareColors.brandCoral,
      child: isLoadingApplications
          ? const Center(
              child: CircularProgressIndicator(
                color: SkillShareColors.brandCoral,
              ),
            )
          : applications.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    EmptyStateWidget(
                      icon: Icons.assignment_outlined,
                      title: "No applications yet.",
                      subtitle:
                          "Apply to open repair jobs to track your status and chat directly with clients.",
                      actionLabel: "Browse Jobs",
                      actionIcon: Icons.search_rounded,
                      onAction: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BrowseJobsScreen(),
                          ),
                        );
                        fetchApplications();
                      },
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                  itemCount: applications.length,
                  itemBuilder: (context, index) {
                    final app =
                        Map<String, dynamic>.from(applications[index] as Map);
                    return _buildApplicationCard(app);
                  },
                ),
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> app) {
    final auth = context.read<AuthProvider>();
    final jobId = (app['jobId'] ?? app['_id'] ?? '').toString();
    final title = app['title']?.toString() ?? 'Unknown Job';
    final clientId = (app['clientId'] is Map
            ? (app['clientId']['_id'] ?? app['clientId']['id'])
            : app['clientId'])
        ?.toString() ??
        '';
    final clientName = app['clientName']?.toString() ??
        (app['clientId'] is Map
            ? app['clientId']['name']?.toString()
            : null) ??
        'Client';
    final location = app['location']?.toString() ?? 'Cagayan de Oro';
    final budgetRaw = app['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty)
        ? (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw')
        : 'Negotiable';
    final status = (app['status'] ?? 'pending').toString().toLowerCase();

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Client: $clientName',
                        style: const TextStyle(
                          fontSize: 13,
                          color: onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildApplicationStatusBadge(status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(
                      fontSize: 13,
                      color: onSurfaceVariant,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    budget,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: outlineVariant),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DirectMessageScreen(
                        jobId: jobId,
                        senderId: auth.userId ?? auth.workerProfileId ?? '',
                        receiverId: clientId,
                        receiverName: clientName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: const Text(
                  'Message Client',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryNavy,
                  foregroundColor: surfaceWhite,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationStatusBadge(String status) {
    Color bg;
    Color fg;
    String label;

    if (status == 'accepted') {
      bg = successContainer;
      fg = successGreen;
      label = 'Accepted';
    } else if (status == 'rejected') {
      bg = errorContainer;
      fg = errorColor;
      label = 'Rejected';
    } else {
      bg = Colors.amber.shade100;
      fg = Colors.amber.shade900;
      label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildShortlistedTab() {
    return RefreshIndicator(
      onRefresh: fetchShortlistedMatches,
      color: SkillShareColors.brandCoral,
      child: isLoadingMatches
          ? const Center(
              child: CircularProgressIndicator(
                color: SkillShareColors.brandCoral,
              ),
            )
          : shortlistedJobs.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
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
                          MaterialPageRoute(
                            builder: (_) => const BrowseJobsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                  itemCount: shortlistedJobs.length,
                  itemBuilder: (context, index) {
                    final rawMap = Map<String, dynamic>.from(
                      shortlistedJobs[index] as Map,
                    );
                    final jobMap = rawMap['jobId'] is Map
                        ? Map<String, dynamic>.from(rawMap['jobId'] as Map)
                        : rawMap;
                    return _buildShortlistedJobCard(jobMap);
                  },
                ),
    );
  }

  Widget _buildOffersTab() {
    final filteredOffers = offers
        .where((offer) => offer['status'] == _selectedOfferStatus)
        .toList();

    return RefreshIndicator(
      onRefresh: fetchOffers,
      color: SkillShareColors.brandCoral,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        children: [
          Wrap(
            spacing: 8,
            children: ['pending', 'accepted', 'rejected'].map((status) {
              final isSelected = _selectedOfferStatus == status;
              final label = '${status[0].toUpperCase()}${status.substring(1)}';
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
                child: CircularProgressIndicator(
                  color: SkillShareColors.brandCoral,
                ),
              ),
            )
          else if (filteredOffers.isEmpty)
            EmptyStateWidget(
              icon: Icons.work_outline_rounded,
              title: "No $_selectedOfferStatus jobs yet.",
              subtitle: "Check back later or browse available jobs to apply.",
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
        ],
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
                child: const Icon(
                  Icons.bookmark_added_rounded,
                  color: successGreen,
                ),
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
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: onSurfaceVariant,
                        ),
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
    final auth = context.read<AuthProvider>();
    final job = offer['jobId'] ?? {};
    final client = offer['clientId'] ?? {};
    final jobId = (job['_id'] ?? job['id'] ?? '').toString();
    final clientId = (client is Map ? (client['_id'] ?? client['id']) : client)
            ?.toString() ??
        '';
    final clientName =
        (client is Map ? client['name'] : null)?.toString() ?? 'Unknown';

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
                  tooltip: 'Message Client',
                  icon: const Icon(Icons.message, color: primaryNavy),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DirectMessageScreen(
                          jobId: jobId,
                          senderId:
                              auth.userId ?? auth.workerProfileId ?? '',
                          receiverId: clientId,
                          receiverName: clientName,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Client: $clientName',
              style: const TextStyle(color: onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    job['location']?.toString() ?? 'Unknown Location',
                    style: const TextStyle(color: onSurfaceVariant),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      onPressed: () =>
                          respondToOffer(offer['_id'].toString(), 'rejected'),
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
                      onPressed: () =>
                          respondToOffer(offer['_id'].toString(), 'accepted'),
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
