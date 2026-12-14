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

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final TextEditingController _searchController = TextEditingController();
  List<SkillSharePosting> _postings = [];
  String _selectedFilter = 'all'; // 'all', 'Pending', 'Approved', 'Rejected'
  bool _isLoading = true;
  final Set<String> _updatingIds = {};

  @override
  void initState() {
    super.initState();
    _fetchAdminPostings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAdminPostings() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated || auth.userRole != 'admin') return;

    setState(() => _isLoading = true);
    try {
      final response = await http
          .get(
            Uri.parse('$apiBaseUrl/api/jobs'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          setState(() {
            _postings = decoded.map((raw) {
              final j = Map<String, dynamic>.from(raw as Map);
              final client = j['clientId'];
              final clientName = client is Map
                  ? (client['name']?.toString() ?? 'Unknown Client')
                  : (j['client']?.toString() ?? 'Client');
              final rawStatus = (j['status'] ?? 'pending_admin').toString().toLowerCase();
              final normalizedStatus =
                  (rawStatus == 'open' || rawStatus == 'approved')
                      ? 'Approved'
                      : rawStatus == 'rejected'
                          ? 'Rejected'
                          : 'Pending';
              return SkillSharePosting(
                id: (j['_id'] ?? j['id'] ?? '').toString(),
                title: j['title']?.toString() ?? 'Untitled Job',
                clientName: clientName,
                location: j['location']?.toString() ?? 'Cagayan de Oro',
                submittedDate: j['createdAt']?.toString().split('T').first ?? 'Recent',
                status: normalizedStatus,
                linkedJob: SkillShareJob.fromJson(j),
              );
            }).toList();
          });
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        _showError('Access Denied. Admins only.');
      }
    } catch (e) {
      if (mounted) {
        showApiErrorSnackBar(context, e);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  int get _totalCount => _postings.length;
  int get _approvedCount =>
      _postings.where((p) => p.status == 'Approved').length;
  int get _pendingCount =>
      _postings.where((p) => p.status == 'Pending').length;

  List<SkillSharePosting> get _filteredPostings {
    final query = _searchController.text.trim().toLowerCase();
    return _postings.where((p) {
      final matchesTab =
          _selectedFilter == 'all' || p.status == _selectedFilter;
      final matchesQuery = query.isEmpty ||
          p.title.toLowerCase().contains(query) ||
          p.clientName.toLowerCase().contains(query) ||
          p.location.toLowerCase().contains(query);
      return matchesTab && matchesQuery;
    }).toList();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: SkillShareColors.lightError,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmStatusUpdate(
    SkillSharePosting posting,
    String targetStatus,
  ) async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated || auth.userRole != 'admin') {
      _showError('Access Denied. Admins only.');
      return;
    }

    final isApprove = targetStatus == 'Approved';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: SkillShareColors.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SkillShareRadius.lg),
            side: const BorderSide(color: SkillShareColors.lightOutlineVariant),
          ),
          title: Text(
            isApprove ? 'Confirm Approval' : 'Confirm Rejection',
            style: SkillShareTextStyles.headlineMd,
          ),
          content: Text(
            isApprove
                ? 'Approve "${posting.title}" so verified local pros can view and apply immediately?'
                : 'Reject "${posting.title}" and notify the client that this posting cannot go live?',
            style: SkillShareTextStyles.bodyMd,
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: SkillShareColors.lightOnSurface,
                side: const BorderSide(
                  color: SkillShareColors.lightOutlineVariant,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SkillShareRadius.full),
                ),
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: isApprove
                    ? SkillShareColors.success
                    : SkillShareColors.lightError,
                foregroundColor: SkillShareColors.lightOnPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SkillShareRadius.full),
                ),
              ),
              child: Text(isApprove ? 'Confirm Approval' : 'Confirm Rejection'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    if (_updatingIds.contains(posting.id)) return;

    final backendStatus = isApprove ? 'open' : 'rejected';
    setState(() => _updatingIds.add(posting.id));
    try {
      final response = await http
          .put(
            Uri.parse('$apiBaseUrl/api/jobs/${posting.id}/status'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({'status': backendStatus}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 401 || response.statusCode == 403) {
        _showError('Access Denied. Admins only.');
        return;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          posting.status = targetStatus;
        });

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                isApprove
                    ? 'Approved "${posting.title}"'
                    : 'Rejected "${posting.title}"',
              ),
              backgroundColor: isApprove
                  ? SkillShareColors.success
                  : SkillShareColors.brandCoral,
              behavior: SnackBarBehavior.floating,
            ),
          );
        await _fetchAdminPostings();
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to update status (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (mounted) {
        showApiErrorSnackBar(context, e);
      }
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(posting.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated || auth.userRole != 'admin') {
      return Scaffold(
        backgroundColor: SkillShareColors.lightBackground,
        appBar: const CustomAppBar(activePage: SkillShareNavPage.jobs),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(SkillShareSpacing.gutterLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 48,
                  color: SkillShareColors.lightError,
                ),
                const SizedBox(height: SkillShareSpacing.gutterMd),
                const Text(
                  'Access Denied. Admins only.',
                  style: SkillShareTextStyles.headlineMd,
                ),
                const SizedBox(height: SkillShareSpacing.gutterLg),
                ElevatedButton(
                  onPressed: () {
                    final target = auth.isAuthenticated
                        ? (auth.userRole == 'worker'
                            ? '/worker-dashboard'
                            : '/jobs')
                        : '/login';
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      target,
                      (r) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SkillShareColors.lightPrimary,
                    foregroundColor: SkillShareColors.lightOnPrimary,
                  ),
                  child: const Text('Return to Dashboard'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final visiblePostings = _filteredPostings;

    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: CustomAppBar(
        activePage: SkillShareNavPage.admin,
        searchController: _searchController,
        onSearchChanged: (_) => setState(() {}),
        onSearchSubmitted: (_) => setState(() {}),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 860;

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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Page Header & Filter Tabs
                            _buildHeaderAndTabs(isDesktop),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            // 3 Summary Metric Cards
                            _buildMetricCards(constraints.maxWidth),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            if (_isLoading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: SkillShareColors.brandCoral,
                                  ),
                                ),
                              )
                            else if (visiblePostings.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(
                                  SkillShareSpacing.gutterXl,
                                ),
                                decoration: BoxDecoration(
                                  color: SkillShareColors.lightSurface,
                                  borderRadius: BorderRadius.circular(
                                    SkillShareRadius.lg,
                                  ),
                                  border: Border.all(
                                    color: SkillShareColors.lightOutlineVariant,
                                  ),
                                ),
                                child: const Column(
                                  children: [
                                    Text(
                                      'No job postings match this view',
                                      style: SkillShareTextStyles.titleMd,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Select another status tab or clear your search query.',
                                      style: SkillShareTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              )
                            else if (isDesktop)
                              _buildDesktopDataTable(visiblePostings)
                            else
                              _buildMobilePostingList(visiblePostings),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const CustomFooter(activePage: SkillShareNavPage.admin),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderAndTabs(bool isDesktop) {
    final headerText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Job Postings & Approvals',
          style: SkillShareTextStyles.headlineLg,
        ),
        SizedBox(height: 4),
        Text(
          'Review incoming client repair requests before they are published to Work | Match.',
          style: SkillShareTextStyles.bodyMd,
        ),
      ],
    );

    final tabs = Wrap(
      spacing: SkillShareSpacing.gutterSm,
      runSpacing: SkillShareSpacing.gutterSm,
      children: [
        _FilterTabButton(
          label: 'All Jobs',
          isSelected: _selectedFilter == 'all',
          onTap: () => setState(() => _selectedFilter = 'all'),
        ),
        _FilterTabButton(
          label: 'Pending',
          isSelected: _selectedFilter == 'Pending',
          onTap: () => setState(() => _selectedFilter = 'Pending'),
        ),
        _FilterTabButton(
          label: 'Approved',
          isSelected: _selectedFilter == 'Approved',
          onTap: () => setState(() => _selectedFilter = 'Approved'),
        ),
        _FilterTabButton(
          label: 'Rejected',
          isSelected: _selectedFilter == 'Rejected',
          onTap: () => setState(() => _selectedFilter = 'Rejected'),
        ),
      ],
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: headerText),
          const SizedBox(width: SkillShareSpacing.gutterLg),
          tabs,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        headerText,
        const SizedBox(height: SkillShareSpacing.gutterMd),
        tabs,
      ],
    );
  }

  Widget _buildMetricCards(double maxWidth) {
    final isWide = maxWidth >= 680;
    final cards = [
      _MetricCard(
        label: 'Total Jobs',
        value: _totalCount.toString(),
        valueColor: SkillShareColors.lightOnSurface,
        icon: Icons.work_outline_rounded,
        iconBg: SkillShareColors.tagBlueBg,
        iconFg: SkillShareColors.tagBlueText,
      ),
      _MetricCard(
        label: 'Approved',
        value: _approvedCount.toString(),
        valueColor: SkillShareColors.success,
        icon: Icons.check_circle_outline_rounded,
        iconBg: SkillShareColors.successContainer,
        iconFg: SkillShareColors.onSuccessContainer,
      ),
      _MetricCard(
        label: 'Pending Approvals',
        value: _pendingCount.toString(),
        valueColor: SkillShareColors.brandCoral,
        icon: Icons.pending_actions_rounded,
        iconBg: SkillShareColors.tagRoseBg,
        iconFg: SkillShareColors.tagRoseText,
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: SkillShareSpacing.gutterLg),
          Expanded(child: cards[1]),
          const SizedBox(width: SkillShareSpacing.gutterLg),
          Expanded(child: cards[2]),
        ],
      );
    }

    return Column(
      children: [
        cards[0],
        const SizedBox(height: SkillShareSpacing.gutterMd),
        cards[1],
        const SizedBox(height: SkillShareSpacing.gutterMd),
        cards[2],
      ],
    );
  }

  Widget _buildDesktopDataTable(List<SkillSharePosting> postings) {
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SkillShareRadius.lg),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 1000),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                SkillShareColors.lightSurfaceContainerLow,
              ),
              dataRowMinHeight: 62,
              dataRowMaxHeight: 72,
              dividerThickness: 1,
              columns: const [
                DataColumn(
                  label: Text('Job Title', style: SkillShareTextStyles.labelMd),
                ),
                DataColumn(
                  label: Text('Client', style: SkillShareTextStyles.labelMd),
                ),
                DataColumn(
                  label: Text('Location', style: SkillShareTextStyles.labelMd),
                ),
                DataColumn(
                  label: Text('Submitted', style: SkillShareTextStyles.labelMd),
                ),
                DataColumn(
                  label: Text('Status', style: SkillShareTextStyles.labelMd),
                ),
                DataColumn(
                  numeric: true,
                  label: Text('Actions', style: SkillShareTextStyles.labelMd),
                ),
              ],
              rows: postings.map((posting) {
                final isApproved = posting.status == 'Approved';
                final isRejected = posting.status == 'Rejected';
                final isUpdating = _updatingIds.contains(posting.id);

                return DataRow(
                  cells: [
                    DataCell(
                      InkWell(
                        onTap: posting.linkedJob == null
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => JobDetailsPage(
                                      job: posting.linkedJob!,
                                    ),
                                  ),
                                );
                              },
                        child: Text(
                          posting.title,
                          style: SkillShareTextStyles.titleMd.copyWith(
                            color: SkillShareColors.lightPrimary,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        posting.clientName,
                        style: SkillShareTextStyles.bodyMd.copyWith(
                          color: SkillShareColors.lightOnSurface,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(posting.location, style: SkillShareTextStyles.bodySm),
                    ),
                    DataCell(
                      Text(
                        posting.submittedDate,
                        style: SkillShareTextStyles.bodySm,
                      ),
                    ),
                    DataCell(_buildStatusBadge(posting.status)),
                    DataCell(
                      isUpdating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Opacity(
                                  opacity: isApproved ? 0.4 : 1.0,
                                  child: ElevatedButton(
                                    onPressed: isApproved
                                        ? null
                                        : () => _confirmStatusUpdate(
                                              posting,
                                              'Approved',
                                            ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: SkillShareColors.success,
                                      disabledBackgroundColor:
                                          SkillShareColors.success,
                                      foregroundColor:
                                          SkillShareColors.onSuccess,
                                      disabledForegroundColor:
                                          SkillShareColors.onSuccess,
                                      elevation: 0,
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: SkillShareSpacing.gutterMd,
                                        vertical: 6,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          SkillShareRadius.full,
                                        ),
                                      ),
                                    ),
                                    child: const Text('Approve'),
                                  ),
                                ),
                                const SizedBox(width: SkillShareSpacing.gutterSm),
                                Opacity(
                                  opacity: isRejected ? 0.4 : 1.0,
                                  child: ElevatedButton(
                                    onPressed: isRejected
                                        ? null
                                        : () => _confirmStatusUpdate(
                                              posting,
                                              'Rejected',
                                            ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          SkillShareColors.lightError,
                                      disabledBackgroundColor:
                                          SkillShareColors.lightError,
                                      foregroundColor:
                                          SkillShareColors.lightOnError,
                                      disabledForegroundColor:
                                          SkillShareColors.lightOnError,
                                      elevation: 0,
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: SkillShareSpacing.gutterMd,
                                        vertical: 6,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          SkillShareRadius.full,
                                        ),
                                      ),
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobilePostingList(List<SkillSharePosting> postings) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: postings.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: SkillShareSpacing.gutterMd),
      itemBuilder: (context, index) {
        final posting = postings[index];
        final isApproved = posting.status == 'Approved';
        final isRejected = posting.status == 'Rejected';
        final isUpdating = _updatingIds.contains(posting.id);

        return Container(
          padding: const EdgeInsets.all(SkillShareSpacing.gutterMd),
          decoration: BoxDecoration(
            color: SkillShareColors.lightSurface,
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
                    child: Text(
                      posting.title,
                      style: SkillShareTextStyles.titleMd.copyWith(
                        color: SkillShareColors.lightPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: SkillShareSpacing.gutterSm),
                  _buildStatusBadge(posting.status),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterXs),
              Text(
                '${posting.clientName} · ${posting.location} · ${posting.submittedDate}',
                style: SkillShareTextStyles.bodySm,
              ),
              const SizedBox(height: SkillShareSpacing.gutterMd),
              if (isUpdating)
                const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: isApproved ? 0.4 : 1.0,
                        child: ElevatedButton(
                          onPressed: isApproved
                              ? null
                              : () =>
                                  _confirmStatusUpdate(posting, 'Approved'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SkillShareColors.success,
                            disabledBackgroundColor: SkillShareColors.success,
                            foregroundColor: SkillShareColors.onSuccess,
                            disabledForegroundColor: SkillShareColors.onSuccess,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                SkillShareRadius.full,
                              ),
                            ),
                          ),
                          child: const Text('Approve'),
                        ),
                      ),
                    ),
                    const SizedBox(width: SkillShareSpacing.gutterSm),
                    Expanded(
                      child: Opacity(
                        opacity: isRejected ? 0.4 : 1.0,
                        child: ElevatedButton(
                          onPressed: isRejected
                              ? null
                              : () =>
                                  _confirmStatusUpdate(posting, 'Rejected'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SkillShareColors.lightError,
                            disabledBackgroundColor:
                                SkillShareColors.lightError,
                            foregroundColor: SkillShareColors.lightOnError,
                            disabledForegroundColor:
                                SkillShareColors.lightOnError,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                SkillShareRadius.full,
                              ),
                            ),
                          ),
                          child: const Text('Reject'),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    if (status == 'Approved') {
      return const SkillSharePillTag(
        label: 'Approved',
        backgroundColor: SkillShareColors.successContainer,
        textColor: SkillShareColors.onSuccessContainer,
      );
    }
    if (status == 'Rejected') {
      return const SkillSharePillTag(
        label: 'Rejected',
        backgroundColor: SkillShareColors.lightErrorContainer,
        textColor: SkillShareColors.lightOnErrorContainer,
      );
    }
    return const SkillSharePillTag(
      label: 'Pending',
      backgroundColor: SkillShareColors.tagRoseBg,
      textColor: SkillShareColors.tagRoseText,
    );
  }
}

class _FilterTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTabButton({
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
          horizontal: SkillShareSpacing.gutterMd,
          vertical: 6,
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
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: SkillShareTextStyles.labelMd),
              const SizedBox(height: 4),
              Text(
                value,
                style: SkillShareTextStyles.headlineLg.copyWith(
                  color: valueColor,
                ),
              ),
            ],
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(SkillShareRadius.md),
            ),
            child: Icon(icon, size: 20, color: iconFg),
          ),
        ],
      ),
    );
  }
}
