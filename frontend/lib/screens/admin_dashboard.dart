import 'package:flutter/material.dart';
import '../core/theme.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Mock Data for the table
  List<Map<String, dynamic>> jobs = [
    {"id": "1", "title": "Cross Circuit — Residential Wiring", "client": "Elena Reyes", "location": "Dapitan", "date": "Dec 13, 2026", "status": "Pending"},
    {"id": "2", "title": "Kitchen Sink Leak & P-Trap", "client": "Carmen Bautista", "location": "Cagayan de Oro", "date": "Dec 12, 2026", "status": "Pending"},
    {"id": "3", "title": "Roof Gutter Waterproofing", "client": "Dante Navarro", "location": "Iligan City", "date": "Dec 12, 2026", "status": "Pending"},
    {"id": "4", "title": "Site Construction Supervisor", "client": "Marco Villanueva", "location": "Cagayan de Oro", "date": "Dec 11, 2026", "status": "Approved"},
    {"id": "5", "title": "Custom Cabinet Hinge", "client": "Rafael Mendoza", "location": "Dapitan", "date": "Dec 10, 2026", "status": "Approved"},
  ];

  String _currentFilter = 'all';

  int get totalJobs => jobs.length;
  int get approvedJobs => jobs.where((j) => j['status'] == 'Approved').length;
  int get pendingJobs => jobs.where((j) => j['status'] == 'Pending').length;

  List<Map<String, dynamic>> get filteredJobs {
    if (_currentFilter == 'all') return jobs;
    return jobs.where((j) => j['status'] == _currentFilter).toList();
  }

  void _updateStatus(String id, String newStatus) {
    setState(() {
      final index = jobs.indexWhere((j) => j['id'] == id);
      if (index != -1) jobs[index]['status'] = newStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBackground,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        elevation: 0,
        title: Row(
          children: [
            Text("/", style: TextStyle(color: const Color(0xFFE11D48), fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            const Text("SKILLSHARE", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold, fontSize: 20, letterSpacing: -0.5)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: primaryNavy),
            onPressed: () {
              // Handle logout logic here
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                const Text("Job Postings & Approvals", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
                const SizedBox(height: 8),
                const Text("Review incoming client repair requests before they are published to Work | Match.", style: TextStyle(color: onSurfaceVariant)),
                const SizedBox(height: 24),

                // Metrics Row
                Row(
                  children: [
                    Expanded(child: _buildMetricCard("Total Jobs", totalJobs.toString(), Colors.blue.shade50, Colors.blue.shade800, Icons.work)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMetricCard("Approved", approvedJobs.toString(), successContainer, successGreen, Icons.check_circle)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMetricCard("Pending Approvals", pendingJobs.toString(), const Color(0xFFFDF2F8), const Color(0xFFBE185D), Icons.pending_actions)),
                  ],
                ),
                const SizedBox(height: 24),

                // Filter Tabs
                Wrap(
                  spacing: 8,
                  children: ['all', 'Pending', 'Approved', 'Rejected'].map((filter) {
                    final isActive = _currentFilter == filter;
                    return ChoiceChip(
                      label: Text(filter == 'all' ? 'All Jobs' : filter),
                      selected: isActive,
                      onSelected: (val) => setState(() => _currentFilter = filter),
                      selectedColor: primaryNavy,
                      labelStyle: TextStyle(color: isActive ? surfaceWhite : onSurfaceVariant, fontWeight: FontWeight.bold),
                      backgroundColor: surfaceWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: isActive ? primaryNavy : outlineVariant),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Table Container
                Container(
                  decoration: BoxDecoration(
                    color: surfaceWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop = constraints.maxWidth > 800;
                      if (isDesktop) {
                        return _buildDesktopTable();
                      } else {
                        return _buildMobileCards();
                      }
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

  Widget _buildMetricCard(String title, String value, Color bg, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, color: onSurfaceVariant, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color),
          )
        ],
      ),
    );
  }

  Widget _buildDesktopTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(bgBackground),
        columns: const [
          DataColumn(label: Text('Job Title', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Location', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Submitted', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: filteredJobs.map((job) {
          return DataRow(cells: [
            DataCell(Text(job['title'], style: const TextStyle(color: primaryNavy, fontWeight: FontWeight.w600))),
            DataCell(Text(job['client'])),
            DataCell(Text(job['location'])),
            DataCell(Text(job['date'])),
            DataCell(_buildStatusBadge(job['status'])),
            DataCell(_buildActions(job)),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _buildMobileCards() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredJobs.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: outlineVariant),
      itemBuilder: (context, index) {
        final job = filteredJobs[index];
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(job['title'], style: const TextStyle(color: primaryNavy, fontWeight: FontWeight.bold))),
                  _buildStatusBadge(job['status']),
                ],
              ),
              const SizedBox(height: 4),
              Text("${job['client']} • ${job['location']} • ${job['date']}", style: const TextStyle(fontSize: 12, color: onSurfaceVariant)),
              const SizedBox(height: 12),
              _buildActions(job),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg = status == 'Approved' ? successContainer : (status == 'Rejected' ? errorContainer : warningContainer);
    Color text = status == 'Approved' ? successGreen : (status == 'Rejected' ? errorColor : onWarningContainer);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: text)),
    );
  }

  Widget _buildActions(Map<String, dynamic> job) {
    if (job['status'] == 'Pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: () => _updateStatus(job['id'], 'Approved'),
            style: ElevatedButton.styleFrom(backgroundColor: successGreen, foregroundColor: surfaceWhite, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0)),
            child: const Text("Approve", style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => _updateStatus(job['id'], 'Rejected'),
            style: ElevatedButton.styleFrom(backgroundColor: errorColor, foregroundColor: surfaceWhite, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0)),
            child: const Text("Reject", style: TextStyle(fontSize: 12)),
          ),
        ],
      );
    }
    return const Text("Action taken", style: TextStyle(fontSize: 12, color: onSurfaceVariant, fontStyle: FontStyle.italic));
  }
}
