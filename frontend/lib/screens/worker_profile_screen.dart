import 'package:flutter/material.dart';

import '../core/theme.dart';

const Color bgBackground = bgGray;
const Color surfaceWhite = Colors.white;
const Color outlineVariant = Color(0xFFE5E7EB);
const Color onSurfaceVariant = textGray;
const Color successContainer = Color(0xFFE6F7F2);
const Color successGreen = Color(0xFF0F766E);

class WorkerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> worker;
  final bool isOwnProfile;

  const WorkerProfileScreen({
    super.key,
    required this.worker,
    this.isOwnProfile = false,
  });

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  bool _isJobsTab = true;

  @override
  Widget build(BuildContext context) {
    final name = widget.worker['userId']?['name'] ?? 'Marco Villanueva';
    final role = widget.worker['roleTitle'] ?? 'Site Construction Supervisor';

    return Scaffold(
      backgroundColor: bgBackground,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        iconTheme: const IconThemeData(color: primaryNavy),
        title: const Text(
          'Pro Profile',
          style: TextStyle(
            color: primaryNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 800;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: surfaceWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: outlineVariant),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: primaryNavy,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Text(
                                    'MV',
                                    style: TextStyle(
                                      color: surfaceWhite,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: primaryNavy,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: successContainer,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.verified,
                                                size: 14,
                                                color: successGreen,
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'Verified Pro',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: successGreen,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      role,
                                      style: const TextStyle(
                                        color: onSurfaceVariant,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Licensed site construction supervisor with 11 years of hands-on experience managing residential builds.',
                                      style: TextStyle(height: 1.5),
                                    ),
                                  ],
                                ),
                              ),
                              if (!widget.isOwnProfile)
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryNavy,
                                  ),
                                  child: const Text('+ Follow'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Divider(color: outlineVariant),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildTag(
                                'Verified Email',
                                const Color(0xFFE6F7F2),
                                const Color(0xFF0F766E),
                              ),
                              _buildTag(
                                'Site Supervision',
                                const Color(0xFFEEF2FF),
                                const Color(0xFF3730A3),
                              ),
                              _buildTag(
                                'Electrical',
                                const Color(0xFFFDF2F8),
                                const Color(0xFFBE185D),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        _buildTab('Jobs & Availability', true),
                        _buildTab('About', false),
                      ],
                    ),
                    const SizedBox(height: 24),
                    isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildMainContent(),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 1,
                                child: _buildSidebar(),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _buildMainContent(),
                              const SizedBox(height: 24),
                              _buildSidebar(),
                            ],
                          ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, bool isJobs) {
    final active = _isJobsTab == isJobs;
    return GestureDetector(
      onTap: () => setState(() => _isJobsTab = isJobs),
      child: Container(
        margin: const EdgeInsets.only(right: 24),
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? primaryNavy : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: active ? primaryNavy : onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (!_isJobsTab) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outlineVariant),
        ),
        child: const Text(
          'Serving homeowners and commercial property managers across Cagayan de Oro since 2015. Every project includes upfront labor estimates.',
          style: TextStyle(height: 1.5),
        ),
      );
    }

    return Column(
      children: [
        _buildJobCard(
          'Site Construction Supervisor — Residential Build',
          '\$45 / hr',
          'Active',
        ),
        _buildJobCard(
          'Panel Upgrade & Load Balancing Inspection',
          '\$180 Fixed',
          'Completed',
        ),
      ],
    );
  }

  Widget _buildJobCard(String title, String price, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(16),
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
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: status == 'Active'
                      ? successContainer
                      : const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    color: status == 'Active'
                        ? successGreen
                        : const Color(0xFF3730A3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pro Performance',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat('100%', 'Match'),
              _buildStat('4.9', 'Rating'),
              _buildStat('11 Yrs', 'Exp'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: primaryNavy,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildTag(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
