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
    {"id": "job-1", "title": "Kitchen Sink Pipe Leak Repair", "client": "Camille Dizon", "status": "Pending"},
    {"id": "job-2", "title": "Main Breaker Panel Upgrade", "client": "Rafael Lim", "status": "Pending"},
    {"id": "job-3", "title": "Site Construction Supervisor", "client": "Althea Gomez", "status": "Pending"},
  ];

  int get pendingCount => jobs.where((job) => job['status'] == 'Pending').length;

  void _updateStatus(int index, String newStatus) {
    setState(() {
      jobs[index]['status'] = newStatus;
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
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: primaryNavy, borderRadius: BorderRadius.circular(4)),
              child: const Center(child: Text("S", style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold))),
            ),
            const SizedBox(width: 12),
            const Text("Admin Portal", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: primaryContainer, borderRadius: BorderRadius.circular(16)),
            child: const Center(child: Text("Operations", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: primaryNavy))),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 16,
            backgroundColor: surfaceContainerHigh,
            child: Icon(Icons.person, size: 20, color: onSurfaceVariant),
          ),
          const SizedBox(width: 16),
        ],
      ),
      // For responsiveness, we use LayoutBuilder to check screen width
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 800;
          
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Desktop Sidebar
              if (isDesktop)
                Container(
                  width: 240,
                  color: surfaceWhite,
                  child: Column(
                    children: [
                      _buildSidebarItem(Icons.dashboard, "Overview", true),
                      _buildSidebarItem(Icons.group, "Users", false),
                      _buildSidebarItem(Icons.work, "Jobs", false),
                      _buildSidebarItem(Icons.bar_chart, "Reports", false),
                    ],
                  ),
                ),
              
              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stats Grid
                      Wrap(
                        spacing: 16, runSpacing: 16,
                        children: [
                          _buildStatCard("Total Users", "1,248", Icons.group, primaryNavy, primaryContainer),
                          _buildStatCard("Active Jobs", "38", Icons.work, accentOrangeText, accentOrangeSoft),
                          _buildStatCard("Revenue", "\$14,820", Icons.payments, successGreen, successContainer),
                          _buildStatCard("Pending Approvals", pendingCount.toString(), Icons.pending_actions, warningColor, warningContainer),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Table Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text("Recent Job Postings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryNavy)),
                          Text("Moderation queue", style: TextStyle(fontSize: 13, color: onSurfaceVariant)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Data Table / List
                      Container(
                        decoration: BoxDecoration(
                          color: surfaceWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: outlineVariant),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: jobs.length,
                          separatorBuilder: (_, __) => const Divider(height: 1, color: outlineVariant),
                          itemBuilder: (context, index) {
                            final job = jobs[index];
                            final isPending = job['status'] == 'Pending';

                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: isDesktop ? 
                                // DESKTOP ROW VIEW
                                Row(
                                  children: [
                                    Expanded(flex: 3, child: Text(job['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: primaryNavy))),
                                    Expanded(flex: 2, child: Text(job['client'], style: const TextStyle(color: onSurfaceVariant))),
                                    Expanded(
                                      flex: 2, 
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: _buildStatusBadge(job['status']),
                                      ),
                                    ),
                                    if (isPending)
                                      Row(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () => _updateStatus(index, 'Approved'),
                                            style: ElevatedButton.styleFrom(backgroundColor: successGreen, foregroundColor: surfaceWhite),
                                            child: const Text("Approve"),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            onPressed: () => _updateStatus(index, 'Rejected'),
                                            style: OutlinedButton.styleFrom(foregroundColor: errorColor, side: const BorderSide(color: errorColor)),
                                            child: const Text("Reject"),
                                          ),
                                        ],
                                      )
                                    else
                                      const SizedBox(width: 150, child: Text("Action taken", style: TextStyle(color: onSurfaceVariant, fontStyle: FontStyle.italic, fontSize: 12))),
                                  ],
                                )
                              : 
                                // MOBILE CARD VIEW
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child: Text(job['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: primaryNavy))),
                                        _buildStatusBadge(job['status']),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text("Client: ${job['client']}", style: const TextStyle(fontSize: 13, color: onSurfaceVariant)),
                                    const SizedBox(height: 12),
                                    if (isPending)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () => _updateStatus(index, 'Approved'),
                                              style: ElevatedButton.styleFrom(backgroundColor: successGreen, foregroundColor: surfaceWhite),
                                              child: const Text("Approve"),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => _updateStatus(index, 'Rejected'),
                                              style: OutlinedButton.styleFrom(foregroundColor: errorColor, side: const BorderSide(color: errorColor)),
                                              child: const Text("Reject"),
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      // Mobile Bottom Nav (Only shows if width < 800)
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) return const SizedBox.shrink();
          return BottomNavigationBar(
            selectedItemColor: primaryNavy,
            unselectedItemColor: onSurfaceVariant,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Overview'),
              BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Users'),
              BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Jobs'),
              BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Reports'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    if (status == 'Approved') {
      bg = successContainer;
      text = onSuccessContainer;
    } else if (status == 'Rejected') {
      bg = errorContainer;
      text = errorColor; // <-- FIXED: Changed from onErrorContainer to errorColor
    } else {
      bg = warningContainer;
      text = onWarningContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text)),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? primaryNavy : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? surfaceWhite : onSurfaceVariant, size: 20),
        title: Text(label, style: TextStyle(color: isActive ? surfaceWhite : onSurfaceVariant, fontWeight: FontWeight.w600, fontSize: 14)),
        onTap: () {},
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, Color bgColor) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: outlineVariant),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, color: onSurfaceVariant, fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
        ],
      ),
    );
  }
}