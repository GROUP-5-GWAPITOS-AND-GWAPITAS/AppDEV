import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../models/skillshare_job.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_footer.dart';
import 'job_details_page.dart';

class WorkerDashboardPage extends StatefulWidget {
  const WorkerDashboardPage({super.key});

  @override
  State<WorkerDashboardPage> createState() => _WorkerDashboardPageState();
}

class _WorkerDashboardPageState extends State<WorkerDashboardPage> {
  List<dynamic> _shortlistedJobs = [];
  List<dynamic> _offers = [];
  bool _isLoadingMatches = true;
  bool _isLoadingOffers = true;
  String _selectedTab = 'pending'; // 'pending' | 'accepted' | 'rejected'

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    await Future.wait([
      _fetchShortlistedMatches(),
      _fetchOffers(),
    ]);
  }

  Future<void> _fetchShortlistedMatches() async {
    setState(() => _isLoadingMatches = true);
    final auth = context.read<AuthProvider>();
    final workerId = auth.workerProfileId ?? auth.userId;

    if (workerId == null || workerId.isEmpty) {
      setState(() => _isLoadingMatches = false);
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
          _shortlistedJobs = decoded is List ? decoded : [];
          _isLoadingMatches = false;
        });
      } else {
        setState(() => _isLoadingMatches = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMatches = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _fetchOffers() async {
    setState(() => _isLoadingOffers = true);
    final workerId = context.read<AuthProvider>().workerProfileId;

    if (workerId == null || workerId.isEmpty) {
      setState(() => _isLoadingOffers = false);
      return;
    }

    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/worker/offers/$workerId'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        setState(() {
          _offers = decoded is List ? decoded : [];
          _isLoadingOffers = false;
        });
      } else {
        setState(() => _isLoadingOffers = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch offers (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingOffers = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _respondToOffer(String offerId, String status) async {
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/worker/offers/$offerId/respond'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'status': status}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        showSuccessSnackBar(context, 'Offer $status!');
        _fetchOffers();
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to update offer (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    }
  }

  void _openBrowseJobs() {
    Navigator.pushNamed(context, '/jobs');
  }

  @override
  Widget build(BuildContext context) {
    final filteredOffers =
        _offers.where((offer) => offer['status'] == _selectedTab).toList();

    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: const CustomAppBar(
        activePage: SkillShareNavPage.workerDashboard,
        titleOverride: 'Worker Dashboard',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openBrowseJobs,
        backgroundColor: SkillShareColors.brandCoral,
        foregroundColor: SkillShareColors.onBrandCoral,
        elevation: 3,
        icon: const Icon(Icons.search),
        label: Text(
          'Browse Jobs',
          style: SkillShareTextStyles.labelLg.copyWith(
            color: SkillShareColors.onBrandCoral,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 860;

          return RefreshIndicator(
            onRefresh: _loadDashboardData,
            color: SkillShareColors.brandCoral,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight > 320
                          ? constraints.maxHeight - 280
                          : 420,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1024),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isDesktop
                                ? SkillShareSpacing.gutterXl
                                : SkillShareSpacing.gutterMd,
                            vertical: SkillShareSpacing.gutterXl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Section 1: Shortlisted Jobs
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Shortlisted Jobs',
                                    style: SkillShareTextStyles.headlineMd,
                                  ),
                                  SkillSharePillTag(
                                    label: '${_shortlistedJobs.length} matched',
                                    backgroundColor: SkillShareColors.tagRoseBg,
                                    textColor: SkillShareColors.brandCoral,
                                  ),
                                ],
                              ),
                              const SizedBox(height: SkillShareSpacing.gutterMd),

                              if (_isLoadingMatches)
                                _buildLoadingCard()
                              else if (_shortlistedJobs.isEmpty)
                                _DashboardEmptyCard(
                                  icon: Icons.bookmark_border_rounded,
                                  title: 'No shortlisted jobs yet',
                                  subtitle:
                                      'When clients shortlist you for a repair job, it will appear here.',
                                  onBrowsePressed: _openBrowseJobs,
                                )
                              else
                                ..._shortlistedJobs.map((item) {
                                  final rawMap =
                                      Map<String, dynamic>.from(item as Map);
                                  final jobMap = rawMap['jobId'] is Map
                                      ? Map<String, dynamic>.from(
                                          rawMap['jobId'] as Map,
                                        )
                                      : rawMap;
                                  return _buildShortlistedCard(jobMap);
                                }),

                              const SizedBox(height: SkillShareSpacing.section),

                              // Section 2: Job Offers
                              const Text(
                                'Job Offers',
                                style: SkillShareTextStyles.headlineMd,
                              ),
                              const SizedBox(height: SkillShareSpacing.gutterMd),

                              // Tab Buttons: Pending / Accepted / Rejected
                              Wrap(
                                spacing: SkillShareSpacing.gutterSm,
                                runSpacing: SkillShareSpacing.gutterSm,
                                children: [
                                  _OfferTabButton(
                                    label: 'Pending',
                                    isSelected: _selectedTab == 'pending',
                                    onTap: () => setState(
                                      () => _selectedTab = 'pending',
                                    ),
                                  ),
                                  _OfferTabButton(
                                    label: 'Accepted',
                                    isSelected: _selectedTab == 'accepted',
                                    onTap: () => setState(
                                      () => _selectedTab = 'accepted',
                                    ),
                                  ),
                                  _OfferTabButton(
                                    label: 'Rejected',
                                    isSelected: _selectedTab == 'rejected',
                                    onTap: () => setState(
                                      () => _selectedTab = 'rejected',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: SkillShareSpacing.gutterMd),

                              if (_isLoadingOffers)
                                _buildLoadingCard()
                              else if (filteredOffers.isEmpty)
                                _DashboardEmptyCard(
                                  icon: Icons.work_outline_rounded,
                                  title: 'No $_selectedTab jobs yet',
                                  subtitle:
                                      'Check back later or browse available jobs to apply.',
                                  onBrowsePressed: _openBrowseJobs,
                                )
                              else
                                ...filteredOffers.map(
                                  (offer) => _buildOfferCard(
                                    offer,
                                    showActions: _selectedTab == 'pending',
                                  ),
                                ),

                              const SizedBox(height: 72),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const CustomFooter(
                    activePage: SkillShareNavPage.workerDashboard,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        border: Border.all(color: SkillShareColors.lightOutlineVariant),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: SkillShareColors.brandCoral),
      ),
    );
  }

  Widget _buildShortlistedCard(Map<String, dynamic> job) {
    final title = job['title']?.toString() ?? 'Shortlisted Job';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';
    final budgetRaw = job['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty)
        ? (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw')
        : 'Negotiable';

    return Padding(
      padding: const EdgeInsets.only(bottom: SkillShareSpacing.gutterMd),
      child: Material(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => JobDetailsPage(job: sampleSkillShareJobs.first),
              ),
            );
          },
          borderRadius: BorderRadius.circular(SkillShareRadius.lg),
          child: Container(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SkillShareRadius.lg),
              border: Border.all(color: SkillShareColors.lightOutlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: SkillShareColors.successContainer,
                    borderRadius: BorderRadius.circular(SkillShareRadius.md),
                  ),
                  child: const Icon(
                    Icons.bookmark_added_rounded,
                    color: SkillShareColors.success,
                  ),
                ),
                const SizedBox(width: SkillShareSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: SkillShareTextStyles.titleMd),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: SkillShareSpacing.gutterMd,
                        children: [
                          Text(location, style: SkillShareTextStyles.bodySm),
                          Text(
                            budget,
                            style: SkillShareTextStyles.labelSm.copyWith(
                              color: SkillShareColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: SkillShareColors.lightOnSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(dynamic offer, {required bool showActions}) {
    final job = offer['jobId'] ?? {};
    final client = offer['clientId'] ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: SkillShareSpacing.gutterMd),
      padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        border: Border.all(color: SkillShareColors.lightOutlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job['title']?.toString() ?? 'Unknown Job',
                  style: SkillShareTextStyles.titleLg,
                ),
              ),
              IconButton(
                tooltip: 'Ask AI Assistant',
                icon: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: SkillShareColors.lightPrimary,
                ),
                onPressed: () => Navigator.pushNamed(context, '/ai-chat'),
              ),
            ],
          ),
          Text(
            'Client: ${client['name'] ?? 'Unknown'}',
            style: SkillShareTextStyles.bodySm,
          ),
          const SizedBox(height: SkillShareSpacing.gutterSm),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: SkillShareColors.lightOnSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  job['location']?.toString() ?? 'Cagayan de Oro',
                  style: SkillShareTextStyles.bodySm,
                ),
              ),
              SkillSharePillTag(
                label: job['budget']?.toString().isNotEmpty == true
                    ? '\$${job['budget']}'
                    : '\$45/hr',
                backgroundColor: SkillShareColors.successContainer,
                textColor: SkillShareColors.onSuccessContainer,
              ),
            ],
          ),
          if (showActions) ...[
            const SizedBox(height: SkillShareSpacing.gutterMd),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        _respondToOffer(offer['_id'].toString(), 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: SkillShareColors.lightError,
                      side: const BorderSide(color: SkillShareColors.lightError),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(SkillShareRadius.full),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: SkillShareSpacing.gutterMd),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        _respondToOffer(offer['_id'].toString(), 'accepted'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SkillShareColors.success,
                      foregroundColor: SkillShareColors.onSuccess,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(SkillShareRadius.full),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DashboardEmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onBrowsePressed;

  const _DashboardEmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onBrowsePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: SkillShareSpacing.gutterLg,
        vertical: SkillShareSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        border: Border.all(color: SkillShareColors.lightOutlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: SkillShareColors.tagRoseBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 28,
              color: SkillShareColors.brandCoral,
            ),
          ),
          const SizedBox(height: SkillShareSpacing.gutterMd),
          Text(
            title,
            style: SkillShareTextStyles.titleMd.copyWith(
              fontWeight: FontWeight.w700,
              color: SkillShareColors.lightOnSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: SkillShareSpacing.gutterXs),
          Text(
            subtitle,
            style: SkillShareTextStyles.bodySm,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: SkillShareSpacing.gutterLg),
          ElevatedButton.icon(
            onPressed: onBrowsePressed,
            icon: const Icon(Icons.search, size: 18),
            label: Text(
              'Browse Jobs',
              style: SkillShareTextStyles.labelLg.copyWith(
                color: SkillShareColors.onBrandCoral,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: SkillShareColors.brandCoral,
              foregroundColor: SkillShareColors.onBrandCoral,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: SkillShareSpacing.gutterLg,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SkillShareRadius.full),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OfferTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SkillShareRadius.full),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SkillShareSpacing.gutterLg,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? SkillShareColors.lightPrimary
              : SkillShareColors.lightSurface,
          borderRadius: BorderRadius.circular(SkillShareRadius.full),
          border: isSelected
              ? null
              : Border.all(color: SkillShareColors.lightOutlineVariant),
        ),
        child: Text(
          label,
          style: SkillShareTextStyles.labelMd.copyWith(
            color: isSelected
                ? SkillShareColors.lightOnPrimary
                : SkillShareColors.lightOnSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
