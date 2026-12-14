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
import 'post_job_screen.dart';

class JobsListPage extends StatefulWidget {
  final String? initialQuery;

  const JobsListPage({super.key, this.initialQuery});

  @override
  State<JobsListPage> createState() => _JobsListPageState();
}

class _JobsListPageState extends State<JobsListPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _locationSearchController = TextEditingController();

  bool _didReadRouteArgs = false;
  bool _onlyVerifiedClients = false;
  final Set<String> _selectedLocations = <String>{};
  String _selectedBudget = 'all';
  final Set<String> _selectedCategories = <String>{};
  final Set<String> _selectedUrgencies = {};
  String _sortBy = 'newest';
  List<SkillShareJob> _jobs = [];
  bool _isLoading = true;

  static const List<String> _allLocations = [
    'Cagayan de Oro',
    'Dapitan',
    'Iligan City',
  ];

  static const List<String> _allCategories = [
    'Electrical',
    'Plumbing',
    'Carpentry',
    'Site Supervision',
  ];

  static const List<Map<String, String>> _urgencyOptions = [
    {'value': 'Urgent', 'label': 'Urgent (8)'},
    {'value': 'This Week', 'label': 'This Week (14)'},
    {'value': 'Flexible', 'label': 'Flexible (22)'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchJobs();
    });
  }

  Future<void> _fetchJobs() async {
    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      final isClient = auth.userRole == 'client' &&
          auth.userId != null &&
          auth.userId!.isNotEmpty;
      final endpoint = isClient
          ? '$apiBaseUrl/api/jobs?clientId=${Uri.encodeComponent(auth.userId!)}'
          : '$apiBaseUrl/api/jobs?status=open';

      final response = await http
          .get(
            Uri.parse(endpoint),
            headers: {
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        final mapped = decoded
            .map((raw) => Map<String, dynamic>.from(raw as Map))
            .where((raw) {
              final status = raw['status']?.toString().trim().toLowerCase() ?? '';
              if (isClient) {
                return status != 'cancelled';
              }
              return status == 'open';
            })
            .map(SkillShareJob.fromJson)
            .toList();

        setState(() {
          _jobs = mapped;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch jobs (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didReadRouteArgs) {
      _didReadRouteArgs = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.isNotEmpty && _searchController.text.isEmpty) {
        _searchController.text = args;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationSearchController.dispose();
    super.dispose();
  }

  bool _matchesBudget(SkillShareJob job) {
    switch (_selectedBudget) {
      case 'under100':
        return job.budgetAmount < 100;
      case '100to300':
        return job.budgetAmount >= 100 && job.budgetAmount <= 300;
      case 'negotiable':
        return job.isNegotiable;
      default:
        return true;
    }
  }

  List<SkillShareJob> get _filteredJobs {
    final query = _searchController.text.trim().toLowerCase();

    final list = _jobs.where((job) {
      final okVerified = !_onlyVerifiedClients || job.isVerifiedClient;
      final okLocation = _selectedLocations.isEmpty ||
          _selectedLocations.any(
            (loc) => job.location.toLowerCase().contains(loc.toLowerCase()),
          );
      final okCategory = _selectedCategories.isEmpty ||
          _selectedCategories.any(
            (cat) => job.category.toLowerCase().contains(cat.toLowerCase()),
          );
      final okBudget = _matchesBudget(job);
      final okUrgency =
          _selectedUrgencies.isEmpty || _selectedUrgencies.contains(job.urgency);

      final searchableText = [
        job.title,
        job.clientName,
        job.location,
        job.category,
        job.summary,
        ...job.tags.map((t) => t.label),
      ].join(' ').toLowerCase();
      final okQuery = query.isEmpty || searchableText.contains(query);

      return okVerified &&
          okLocation &&
          okCategory &&
          okBudget &&
          okUrgency &&
          okQuery;
    }).toList();

    if (_sortBy == 'budget') {
      list.sort((a, b) => b.budgetAmount.compareTo(a.budgetAmount));
    } else if (_sortBy == 'matches') {
      list.sort((a, b) => b.impressions.compareTo(a.impressions));
    }
    return list;
  }

  void _resetFilters() {
    setState(() {
      _onlyVerifiedClients = false;
      _selectedLocations.clear();
      _locationSearchController.clear();
      _selectedBudget = 'all';
      _selectedCategories.clear();
      _selectedUrgencies.clear();
      _searchController.clear();
      _sortBy = 'newest';
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredJobs = _filteredJobs;
    final isClient = context.watch<AuthProvider>().userRole == 'client';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: SkillShareColors.lightBackground,
      floatingActionButton: isClient
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostJobScreen()),
                );
                _fetchJobs();
              },
              backgroundColor: accentOrange,
              foregroundColor: primaryNavy,
              icon: const Icon(Icons.add),
              label: const Text(
                'Post a Repair Job',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      appBar: CustomAppBar(
        activePage: SkillShareNavPage.jobs,
        searchController: _searchController,
        onSearchChanged: (_) => setState(() {}),
        onSearchSubmitted: (_) => setState(() {}),
        onOpenMobileFilters: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: Drawer(
        backgroundColor: SkillShareColors.lightSurface,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
            child: _buildFilterSidebar(inDrawer: true),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 960;

          return SingleChildScrollView(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 320
                        ? constraints.maxHeight - 280
                        : 400,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop
                              ? SkillShareSpacing.gutterXl
                              : SkillShareSpacing.gutterMd,
                          vertical: SkillShareSpacing.section,
                        ),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 280,
                                    child: _buildFilterSidebar(),
                                  ),
                                  const SizedBox(width: SkillShareSpacing.gutterXl),
                                  Expanded(
                                    child: _buildJobsColumn(
                                      filteredJobs,
                                      showMobileFilterButton: false,
                                    ),
                                  ),
                                ],
                              )
                            : _buildJobsColumn(
                                filteredJobs,
                                showMobileFilterButton: true,
                              ),
                      ),
                    ),
                  ),
                ),
                const CustomFooter(activePage: SkillShareNavPage.jobs),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterSidebar({bool inDrawer = false}) {
    final locationQuery = _locationSearchController.text.trim().toLowerCase();
    final visibleLocations = _allLocations
        .where((loc) =>
            locationQuery.isEmpty || loc.toLowerCase().contains(locationQuery))
        .toList();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('All Filters', style: SkillShareTextStyles.titleLg),
            TextButton(
              onPressed: _resetFilters,
              style: TextButton.styleFrom(
                foregroundColor: SkillShareColors.lightPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Reset',
                style: SkillShareTextStyles.labelSm.copyWith(
                  color: SkillShareColors.lightPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SkillShareSpacing.gutterMd),
        const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),

        // Verified Clients Toggle
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SkillShareSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Verified Clients', style: SkillShareTextStyles.labelLg),
                  Switch(
                    value: _onlyVerifiedClients,
                    activeColor: SkillShareColors.lightOnPrimary,
                    activeTrackColor: SkillShareColors.lightPrimary,
                    onChanged: (val) => setState(() => _onlyVerifiedClients = val),
                  ),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterXs),
              const Text(
                'Only show ID & phone verified posts',
                style: SkillShareTextStyles.bodySm,
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),

        // Locations
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SkillShareSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Locations', style: SkillShareTextStyles.labelLg),
                  Icon(Icons.expand_less,
                      size: 18, color: SkillShareColors.lightOnSurfaceVariant),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              TextField(
                controller: _locationSearchController,
                onChanged: (_) => setState(() {}),
                style: SkillShareTextStyles.bodySm.copyWith(
                  color: SkillShareColors.lightOnSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Search city',
                  hintStyle: SkillShareTextStyles.bodySm,
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 16,
                    color: SkillShareColors.lightOnSurfaceVariant,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: SkillShareSpacing.gutterMd,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SkillShareRadius.full),
                    borderSide:
                        const BorderSide(color: SkillShareColors.lightOutlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SkillShareRadius.full),
                    borderSide:
                        const BorderSide(color: SkillShareColors.lightOutlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SkillShareRadius.full),
                    borderSide: const BorderSide(color: SkillShareColors.lightPrimary),
                  ),
                ),
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              ...visibleLocations.map(
                (city) => _FilterCheckboxRow(
                  label: city,
                  value: _selectedLocations.contains(city),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedLocations.add(city);
                      } else {
                        _selectedLocations.remove(city);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),

        // Budget & Rate
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SkillShareSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Budget & Rate', style: SkillShareTextStyles.labelLg),
                  Icon(Icons.expand_less,
                      size: 18, color: SkillShareColors.lightOnSurfaceVariant),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              ...[
                {'value': 'all', 'label': 'All Budgets'},
                {'value': 'under100', 'label': 'Under \$100'},
                {'value': '100to300', 'label': '\$100 – \$300'},
                {'value': 'negotiable', 'label': 'Negotiable'},
              ].map(
                (opt) => _FilterRadioRow(
                  label: opt['label']!,
                  value: opt['value']!,
                  groupValue: _selectedBudget,
                  onChanged: (val) => setState(() => _selectedBudget = val!),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),

        // Trade Category
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SkillShareSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Trade Category', style: SkillShareTextStyles.labelLg),
                  Icon(Icons.expand_less,
                      size: 18, color: SkillShareColors.lightOnSurfaceVariant),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              ..._allCategories.map(
                (cat) => _FilterCheckboxRow(
                  label: cat,
                  value: _selectedCategories.contains(cat),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedCategories.add(cat);
                      } else {
                        _selectedCategories.remove(cat);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),

        // Job Urgency
        Padding(
          padding: const EdgeInsets.only(top: SkillShareSpacing.gutterMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Job Urgency', style: SkillShareTextStyles.labelLg),
                  Icon(Icons.expand_less,
                      size: 18, color: SkillShareColors.lightOnSurfaceVariant),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              Wrap(
                spacing: SkillShareSpacing.gutterSm,
                runSpacing: SkillShareSpacing.gutterSm,
                children: _urgencyOptions.map((item) {
                  final val = item['value']!;
                  final isSelected = _selectedUrgencies.contains(val);
                  return FilterChip(
                    label: Text(
                      item['label']!,
                      style: SkillShareTextStyles.labelSm.copyWith(
                        color: isSelected
                            ? SkillShareColors.lightOnPrimary
                            : SkillShareColors.lightOnSurfaceVariant,
                      ),
                    ),
                    selected: isSelected,
                    showCheckmark: false,
                    selectedColor: SkillShareColors.lightPrimary,
                    backgroundColor: SkillShareColors.lightSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SkillShareRadius.full),
                      side: BorderSide(
                        color: isSelected
                            ? SkillShareColors.lightPrimary
                            : SkillShareColors.lightOutlineVariant,
                      ),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedUrgencies.add(val);
                        } else {
                          _selectedUrgencies.remove(val);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );

    if (inDrawer) return content;

    return Container(
      padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        border: Border.all(color: SkillShareColors.lightOutlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _buildJobsColumn(
    List<SkillShareJob> jobs, {
    required bool showMobileFilterButton,
  }) {
    final isClient = context.watch<AuthProvider>().userRole == 'client';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isClient) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostJobScreen()),
                );
              },
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              label: const Text(
                'Post a Repair Job',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentOrange,
                foregroundColor: primaryNavy,
                padding: const EdgeInsets.symmetric(
                  horizontal: SkillShareSpacing.gutterLg,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SkillShareRadius.full),
                ),
              ),
            ),
          ),
          const SizedBox(height: SkillShareSpacing.gutterMd),
        ],
        if (showMobileFilterButton) ...[
          // Mobile/tablet search bar + filter drawer trigger
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search jobs, trades, or cities...',
                    hintStyle: SkillShareTextStyles.bodySm,
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: SkillShareColors.lightOnSurfaceVariant,
                    ),
                    filled: true,
                    fillColor: SkillShareColors.lightSurface,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: SkillShareSpacing.gutterMd,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SkillShareRadius.full),
                      borderSide:
                          const BorderSide(color: SkillShareColors.lightOutlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(SkillShareRadius.full),
                      borderSide:
                          const BorderSide(color: SkillShareColors.lightOutlineVariant),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SkillShareSpacing.gutterSm),
              OutlinedButton.icon(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Filters'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SkillShareColors.lightPrimary,
                  backgroundColor: SkillShareColors.lightSurface,
                  side: const BorderSide(color: SkillShareColors.lightOutlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SkillShareRadius.full),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: SkillShareSpacing.gutterMd,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SkillShareSpacing.gutterMd),
        ],

        // Results Header + Sort Dropdown
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      jobs.length == 1
                          ? '1 open repair job found'
                          : '${jobs.length} open repair jobs found',
                      style: SkillShareTextStyles.labelLg,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Refresh jobs',
                    onPressed: _fetchJobs,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: primaryNavy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SkillShareSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SkillShareSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                color: SkillShareColors.lightSurface,
                borderRadius: BorderRadius.circular(SkillShareRadius.full),
                border: Border.all(color: SkillShareColors.lightOutlineVariant),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _sortBy,
                  isDense: true,
                  style: SkillShareTextStyles.labelMd,
                  items: const [
                    DropdownMenuItem(
                      value: 'newest',
                      child: Text('Sort By: Newest First'),
                    ),
                    DropdownMenuItem(
                      value: 'budget',
                      child: Text('Sort By: Highest Budget'),
                    ),
                    DropdownMenuItem(
                      value: 'matches',
                      child: Text('Sort By: Most Impressions'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _sortBy = val);
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SkillShareSpacing.gutterMd),

        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(
              child: CircularProgressIndicator(color: accentOrange),
            ),
          )
        else if (_jobs.isEmpty)
          Container(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterXl),
            decoration: BoxDecoration(
              color: SkillShareColors.lightSurface,
              borderRadius: BorderRadius.circular(SkillShareRadius.lg),
              border: Border.all(color: SkillShareColors.lightOutlineVariant),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: SkillShareColors.tagBlueBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.work_off_outlined,
                    color: SkillShareColors.tagBlueText,
                  ),
                ),
                const SizedBox(height: SkillShareSpacing.gutterMd),
                const Text(
                  'No approved jobs available right now. Check back later!',
                  style: SkillShareTextStyles.titleLg,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkillShareSpacing.gutterXs),
                const Text(
                  'Once an admin approves posted jobs, they will appear here automatically.',
                  style: SkillShareTextStyles.bodyMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkillShareSpacing.gutterLg),
                ElevatedButton.icon(
                  onPressed: _fetchJobs,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Refresh Jobs'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryNavy,
                    foregroundColor: surfaceWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SkillShareRadius.full),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: SkillShareSpacing.gutterLg,
                      vertical: SkillShareSpacing.gutterSm,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (jobs.isEmpty)
          Container(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterXl),
            decoration: BoxDecoration(
              color: SkillShareColors.lightSurface,
              borderRadius: BorderRadius.circular(SkillShareRadius.lg),
              border: Border.all(color: SkillShareColors.lightOutlineVariant),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: SkillShareColors.tagBlueBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_off_rounded,
                    color: SkillShareColors.tagBlueText,
                  ),
                ),
                const SizedBox(height: SkillShareSpacing.gutterMd),
                const Text(
                  'No matching repair jobs found',
                  style: SkillShareTextStyles.titleLg,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkillShareSpacing.gutterXs),
                const Text(
                  'Try adjusting your trade categories, location, budget range, or search keywords.',
                  style: SkillShareTextStyles.bodyMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: SkillShareSpacing.gutterLg),
                ElevatedButton(
                  onPressed: _resetFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SkillShareColors.lightPrimary,
                    foregroundColor: SkillShareColors.lightOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SkillShareRadius.full),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: SkillShareSpacing.gutterLg,
                      vertical: SkillShareSpacing.gutterSm,
                    ),
                  ),
                  child: const Text('Reset All Filters'),
                ),
              ],
            ),
          )
        else
          ...jobs.map(
            (job) => Padding(
              padding: const EdgeInsets.only(bottom: SkillShareSpacing.gutterMd),
              child: _JobListCard(
                job: job,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JobDetailsPage(job: job),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _JobListCard extends StatelessWidget {
  final SkillShareJob job;
  final VoidCallback onTap;

  const _JobListCard({required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SkillShareColors.lightSurface,
      borderRadius: BorderRadius.circular(SkillShareRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        hoverColor: SkillShareColors.lightSurfaceContainerLow,
        child: Container(
          padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SkillShareRadius.lg),
            border: Border.all(color: SkillShareColors.lightOutlineVariant),
          ),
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
                        Text(job.title, style: SkillShareTextStyles.titleLg),
                        if (job.rawStatus != null && job.rawStatus!.isNotEmpty) ...[
                          const SizedBox(height: SkillShareSpacing.gutterXs),
                          JobStatusBadge(status: job.rawStatus, fontSize: 11),
                        ],
                        const SizedBox(height: SkillShareSpacing.gutterXs),
                        Wrap(
                          spacing: SkillShareSpacing.gutterSm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              job.clientName,
                              style: SkillShareTextStyles.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: SkillShareColors.lightOnSurface,
                              ),
                            ),
                            const Text('·', style: SkillShareTextStyles.bodySm),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 15,
                                  color: SkillShareColors.brandCoral,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${job.rating.toStringAsFixed(1)} | ${job.impressions} Impressions',
                                  style: SkillShareTextStyles.bodySm,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: SkillShareSpacing.gutterMd),
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: job.avatarBg,
                      borderRadius: BorderRadius.circular(SkillShareRadius.md),
                    ),
                    child: Text(
                      job.initials,
                      style: SkillShareTextStyles.titleMd.copyWith(
                        color: job.avatarFg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),

              Wrap(
                spacing: SkillShareSpacing.gutterLg,
                runSpacing: SkillShareSpacing.gutterXs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        size: 16,
                        color: SkillShareColors.lightOnSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(job.budgetDisplay, style: SkillShareTextStyles.bodySm),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: SkillShareColors.lightOnSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(job.location, style: SkillShareTextStyles.bodySm),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),

              Text(job.summary, style: SkillShareTextStyles.bodyMd),
              const SizedBox(height: SkillShareSpacing.gutterMd),

              Wrap(
                spacing: SkillShareSpacing.gutterSm,
                runSpacing: SkillShareSpacing.gutterSm,
                children: job.tags
                    .map(
                      (tag) => SkillSharePillTag(
                        label: tag.label,
                        backgroundColor: tag.backgroundColor,
                        textColor: tag.textColor,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: SkillShareSpacing.gutterMd),

              Text(job.postedAgo, style: SkillShareTextStyles.labelSm),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterCheckboxRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _FilterCheckboxRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(SkillShareRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                activeColor: SkillShareColors.lightPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: SkillShareSpacing.gutterSm),
            Expanded(
              child: Text(
                label,
                style: SkillShareTextStyles.bodySm.copyWith(
                  color: SkillShareColors.lightOnSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRadioRow extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const _FilterRadioRow({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(SkillShareRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Radio<String>(
                value: value,
                groupValue: groupValue,
                activeColor: SkillShareColors.lightPrimary,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: SkillShareSpacing.gutterSm),
            Expanded(
              child: Text(
                label,
                style: SkillShareTextStyles.bodySm.copyWith(
                  color: SkillShareColors.lightOnSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
