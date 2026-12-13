import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'job_details_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<Map<String, dynamic>> jobs = [];
  bool isLoading = true;
  final Set<String> _updatingJobIds = {};
  int _selectedNavIndex = 0; // 0: Overview (All), 1: Pending, 2: Approved, 3: Rejected

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    setState(() => isLoading = true);
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/worker/all-jobs'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          jobs = decoded.map((j) => Map<String, dynamic>.from(j as Map)).toList();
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

  int get pendingCount => jobs.where((job) => _isPending(job)).length;
  int get approvedCount =>
      jobs.where((job) => _normalizedStatus(job) == 'approved').length;

  String _normalizedStatus(Map<String, dynamic> job) {
    return (job['status'] ?? 'Pending').toString().trim().toLowerCase();
  }

  bool _isPending(Map<String, dynamic> job) {
    final s = _normalizedStatus(job);
    return s == 'pending' || s == 'finding pros...';
  }

  String _displayStatus(Map<String, dynamic> job) {
    final raw = (job['status'] ?? 'Pending').toString();
    if (raw.toLowerCase() == 'finding pros...') return 'Pending';
    return raw;
  }

  List<Map<String, dynamic>> get _filteredJobs {
    if (_selectedNavIndex == 1) {
      return jobs.where((j) => _isPending(j)).toList();
    } else if (_selectedNavIndex == 2) {
      return jobs.where((j) => _normalizedStatus(j) == 'approved').toList();
    } else if (_selectedNavIndex == 3) {
      return jobs.where((j) => _normalizedStatus(j) == 'rejected').toList();
    }
    return jobs;
  }

  Future<void> _updateStatus(Map<String, dynamic> job, String newStatus) async {
    final jobId = (job['_id'] ?? job['id'])?.toString();
    if (jobId == null || jobId.isEmpty) return;
    if (_updatingJobIds.contains(jobId)) return;

    final auth = context.read<AuthProvider>();
    setState(() => _updatingJobIds.add(jobId));

    try {
      final response = await http
          .put(
            Uri.parse('$apiBaseUrl/api/jobs/$jobId'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({'status': newStatus}),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          job['status'] = newStatus;
          _updatingJobIds.remove(jobId);
        });
        showSuccessSnackBar(context, 'Job marked as $newStatus.');
      } else {
        setState(() => _updatingJobIds.remove(jobId));
        showApiErrorSnackBar(
          context,
          Exception('Failed to update status (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _updatingJobIds.remove(jobId));
      showApiErrorSnackBar(context, e);
    }
  }

  String _clientName(Map<String, dynamic> job) {
    final client = job['clientId'];
    if (client is Map) {
      return client['name']?.toString() ?? 'Unknown Client';
    }
    return job['client']?.toString() ?? 'Client';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 800;
        final visibleJobs = _filteredJobs;

        return Scaffold(
          backgroundColor: desktopOuterGrey,
          appBar: AppBar(
            backgroundColor: surfaceWhite,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: primaryNavy,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Center(
                    child: Text(
                      "S",
                      style: TextStyle(
                        color: surfaceWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Admin Portal",
                  style: TextStyle(
                    color: primaryNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
            actions: [
              if (isDesktop)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      "Operations",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: primaryNavy,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh Jobs',
                icon: const Icon(Icons.refresh_rounded, color: primaryNavy),
                onPressed: _fetchJobs,
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () => context.read<AuthProvider>().logout(),
                  icon: const Icon(Icons.logout_rounded, color: errorColor, size: 18),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      color: errorColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: outlineVariant),
            ),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop)
                Container(
                  width: 220,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    color: surfaceWhite,
                    border: Border(right: BorderSide(color: outlineVariant)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      _buildSidebarItem(Icons.dashboard, "All Jobs", 0),
                      _buildSidebarItem(Icons.pending_actions, "Pending", 1),
                      _buildSidebarItem(Icons.check_circle_outline, "Approved", 2),
                      _buildSidebarItem(Icons.cancel_outlined, "Rejected", 3),
                    ],
                  ),
                ),
              Expanded(
                child: ResponsiveConstrainedBody(
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: accentOrange),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchJobs,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  children: [
                                    _buildStatCard(
                                      "Total Jobs",
                                      jobs.length.toString(),
                                      Icons.work,
                                      primaryNavy,
                                      primaryContainer,
                                    ),
                                    _buildStatCard(
                                      "Approved",
                                      approvedCount.toString(),
                                      Icons.check_circle_outline,
                                      successGreen,
                                      successContainer,
                                    ),
                                    _buildStatCard(
                                      "Pending Approvals",
                                      pendingCount.toString(),
                                      Icons.pending_actions,
                                      warningColor,
                                      warningContainer,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 32),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Job Postings",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: primaryNavy,
                                      ),
                                    ),
                                    Text(
                                      "${visibleJobs.length} shown",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                if (visibleJobs.isEmpty)
                                  EmptyStateWidget(
                                    icon: Icons.inbox_outlined,
                                    title: 'No jobs found',
                                    subtitle: _selectedNavIndex == 0
                                        ? 'There are no job postings in the moderation queue yet.'
                                        : 'No jobs match this status filter.',
                                    actionLabel: _selectedNavIndex != 0
                                        ? 'Show All Jobs'
                                        : 'Refresh',
                                    actionIcon: _selectedNavIndex != 0
                                        ? Icons.list_alt_rounded
                                        : Icons.refresh_rounded,
                                    onAction: () {
                                      if (_selectedNavIndex != 0) {
                                        setState(() => _selectedNavIndex = 0);
                                      } else {
                                        _fetchJobs();
                                      }
                                    },
                                  )
                                else if (isDesktop)
                                  _buildDesktopTable(visibleJobs)
                                else
                                  _buildMobileCards(visibleJobs),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : BottomNavigationBar(
                  currentIndex: _selectedNavIndex,
                  selectedItemColor: primaryNavy,
                  unselectedItemColor: onSurfaceVariant,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: surfaceWhite,
                  onTap: (idx) => setState(() => _selectedNavIndex = idx),
                  items: const [
                    BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'All'),
                    BottomNavigationBarItem(icon: Icon(Icons.pending_actions), label: 'Pending'),
                    BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline), label: 'Approved'),
                    BottomNavigationBarItem(icon: Icon(Icons.cancel_outlined), label: 'Rejected'),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildDesktopTable(List<Map<String, dynamic>> visibleJobs) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: surfaceContainer,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    "Job Title",
                    style: TextStyle(fontWeight: FontWeight.bold, color: primaryNavy, fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Client",
                    style: TextStyle(fontWeight: FontWeight.bold, color: primaryNavy, fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "Status",
                    style: TextStyle(fontWeight: FontWeight.bold, color: primaryNavy, fontSize: 13),
                  ),
                ),
                SizedBox(
                  width: 195,
                  child: Text(
                    "Actions",
                    style: TextStyle(fontWeight: FontWeight.bold, color: primaryNavy, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: outlineVariant),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleJobs.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: outlineVariant),
            itemBuilder: (context, index) {
              final job = visibleJobs[index];
              final jobId = (job['_id'] ?? job['id'] ?? '').toString();
              final isPending = _isPending(job);
              final isBusy = _updatingJobIds.contains(jobId);

              return InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          job['title']?.toString() ?? 'Untitled Job',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: primaryNavy),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          _clientName(job),
                          style: const TextStyle(color: onSurfaceVariant),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _buildStatusBadge(_displayStatus(job)),
                        ),
                      ),
                      SizedBox(
                        width: 195,
                        child: isBusy
                            ? const Align(
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : isPending
                                ? Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => _updateStatus(job, 'Approved'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: successGreen,
                                          foregroundColor: surfaceWhite,
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                        ),
                                        child: const Text("Approve"),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton(
                                        onPressed: () => _updateStatus(job, 'Rejected'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: errorColor,
                                          side: const BorderSide(color: errorColor),
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                        ),
                                        child: const Text("Reject"),
                                      ),
                                    ],
                                  )
                                : const Text(
                                    "Action taken",
                                    style: TextStyle(
                                      color: onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                      fontSize: 12,
                                    ),
                                  ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCards(List<Map<String, dynamic>> visibleJobs) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: visibleJobs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final job = visibleJobs[index];
        final jobId = (job['_id'] ?? job['id'] ?? '').toString();
        final isPending = _isPending(job);
        final isBusy = _updatingJobIds.contains(jobId);

        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
          ),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        job['title']?.toString() ?? 'Untitled Job',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryNavy,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(_displayStatus(job)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "Client: ${_clientName(job)}",
                  style: const TextStyle(fontSize: 13, color: onSurfaceVariant),
                ),
                if (isPending) ...[
                  const SizedBox(height: 12),
                  if (isBusy)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _updateStatus(job, 'Approved'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: successGreen,
                              foregroundColor: surfaceWhite,
                            ),
                            child: const Text("Approve"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _updateStatus(job, 'Rejected'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: errorColor,
                              side: const BorderSide(color: errorColor),
                            ),
                            child: const Text("Reject"),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    final lower = status.toLowerCase();
    if (lower == 'approved' || lower == 'completed') {
      bg = successContainer;
      text = onSuccessContainer;
    } else if (lower == 'rejected' || lower == 'cancelled') {
      bg = errorContainer;
      text = errorColor;
    } else {
      bg = warningContainer;
      text = onWarningContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text),
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, int index) {
    final isActive = _selectedNavIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? primaryNavy : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? surfaceWhite : onSurfaceVariant,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? surfaceWhite : onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        onTap: () => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryNavy,
            ),
          ),
        ],
      ),
    );
  }
}
