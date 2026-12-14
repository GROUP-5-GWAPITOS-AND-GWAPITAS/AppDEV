import 'package:flutter/material.dart';
import '../core/theme.dart';

class BrowseJobsScreen extends StatefulWidget {
  const BrowseJobsScreen({super.key});

  @override
  State<BrowseJobsScreen> createState() => _BrowseJobsScreenState();
}

class _BrowseJobsScreenState extends State<BrowseJobsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  // Mock data
  final List<Map<String, dynamic>> allJobs = [
    {"title": "Cross Circuit — Residential Wiring Repair", "client": "Elena Reyes", "price": "\$75 – \$120", "location": "Dapitan", "category": "Electrical", "tags": ["Electrical", "Wiring", "Urgent"]},
    {"title": "Site Construction Supervisor", "client": "Marco Villanueva", "price": "\$45 / hr", "location": "Cagayan de Oro", "category": "Site Supervision", "tags": ["Site Supervision", "Renovation"]},
    {"title": "Kitchen Sink Leak & P-Trap Replacement", "client": "Carmen Bautista", "price": "\$75 Fixed", "location": "Cagayan de Oro", "category": "Plumbing", "tags": ["Plumbing", "Pipe Repair"]},
    {"title": "Custom Cabinet Hinge & Frame Restoration", "client": "Rafael Mendoza", "price": "\$140 – \$180", "location": "Dapitan", "category": "Carpentry", "tags": ["Carpentry", "Cabinetry"]},
  ];

  List<Map<String, dynamic>> get filteredJobs {
    if (_searchQuery.isEmpty) return allJobs;
    return allJobs.where((job) => 
      job['title'].toLowerCase().contains(_searchQuery.toLowerCase()) || 
      job['category'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBackground,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        title: const Text("Browse Repair Jobs", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: primaryNavy),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 800;
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: isDesktop 
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 1, child: _buildFilterSidebar()),
                        const SizedBox(width: 24),
                        Expanded(flex: 3, child: _buildJobList()),
                      ],
                    )
                  : Column(
                      children: [
                        _buildFilterSidebar(),
                        const SizedBox(height: 24),
                        _buildJobList(),
                      ],
                    ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSidebar() {
    return Container(
      padding: const EdgeInsets.all(20),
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
              const Text("All Filters", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryNavy)),
              TextButton(
                onPressed: () {},
                child: const Text("Reset", style: TextStyle(color: primaryNavy)),
              )
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          const Text("Search", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: "Search jobs...",
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 24),
          const Text("Locations", style: TextStyle(fontWeight: FontWeight.bold)),
          CheckboxListTile(title: const Text("Cagayan de Oro", style: TextStyle(fontSize: 14)), value: true, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
          CheckboxListTile(title: const Text("Dapitan", style: TextStyle(fontSize: 14)), value: true, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
          CheckboxListTile(title: const Text("Iligan", style: TextStyle(fontSize: 14)), value: false, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
          const SizedBox(height: 16),
          const Text("Trade Category", style: TextStyle(fontWeight: FontWeight.bold)),
          CheckboxListTile(title: const Text("Electrical", style: TextStyle(fontSize: 14)), value: true, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
          CheckboxListTile(title: const Text("Plumbing", style: TextStyle(fontSize: 14)), value: true, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
          CheckboxListTile(title: const Text("Carpentry", style: TextStyle(fontSize: 14)), value: true, onChanged: (v) {}, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading),
        ],
      ),
    );
  }

  Widget _buildJobList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("${filteredJobs.length} open repair jobs found", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        ...filteredJobs.map((job) => _buildJobCard(job)).toList(),
      ],
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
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
              Expanded(child: Text(job['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryNavy))),
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: const Color(0xFFEEF2FF), borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text(job['client'].substring(0, 2), style: const TextStyle(color: Color(0xFF3730A3), fontWeight: FontWeight.bold))),
              )
            ],
          ),
          const SizedBox(height: 4),
          Text("${job['client']} · 4.8 ★", style: const TextStyle(fontSize: 12, color: onSurfaceVariant)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.attach_money, size: 16, color: onSurfaceVariant),
              const SizedBox(width: 4),
              Text(job['price'], style: const TextStyle(fontWeight: FontWeight.bold, color: onSurfaceVariant)),
              const SizedBox(width: 16),
              const Icon(Icons.location_on, size: 16, color: onSurfaceVariant),
              const SizedBox(width: 4),
              Text(job['location'], style: const TextStyle(color: onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (job['tags'] as List<String>).map((tag) => _buildTag(tag)).toList(),
          )
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    Color bg = const Color(0xFFE6F7F2);
    Color textColor = const Color(0xFF0F766E);
    
    if (text == 'Wiring' || text == 'Site Supervision') {
      bg = const Color(0xFFEEF2FF); textColor = const Color(0xFF3730A3);
    } else if (text == 'Urgent' || text == 'Carpentry') {
      bg = const Color(0xFFFDF2F8); textColor = const Color(0xFFBE185D);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(text, style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
