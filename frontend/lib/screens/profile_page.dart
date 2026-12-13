import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/skillshare_job.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_footer.dart';
import 'job_details_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleFollow() {
    setState(() => _isFollowing = !_isFollowing);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isFollowing
                ? 'Following Marco Villanueva'
                : 'Unfollowed Marco Villanueva',
          ),
          backgroundColor: _isFollowing
              ? SkillShareColors.success
              : SkillShareColors.lightPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: const CustomAppBar(activePage: SkillShareNavPage.profile),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Pro Profile Banner Card
                            _buildBannerCard(isDesktop),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            // TabBar matching HTML tabs ("About", "Jobs & Availability")
                            Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: SkillShareColors.lightOutlineVariant,
                                  ),
                                ),
                              ),
                              child: TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                tabAlignment: TabAlignment.start,
                                labelColor: SkillShareColors.lightPrimary,
                                unselectedLabelColor:
                                    SkillShareColors.lightOnSurfaceVariant,
                                labelStyle: SkillShareTextStyles.titleMd,
                                indicatorColor: SkillShareColors.lightPrimary,
                                indicatorWeight: 2,
                                dividerColor: Colors.transparent,
                                tabs: const [
                                  Tab(text: 'About'),
                                  Tab(text: 'Jobs & Availability'),
                                ],
                              ),
                            ),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            // Main Content + Right Sidebar
                            if (isDesktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 8,
                                    child: _buildTabContent(isDesktop: true),
                                  ),
                                  const SizedBox(width: SkillShareSpacing.gutterXl),
                                  Expanded(
                                    flex: 4,
                                    child: _buildSidebar(),
                                  ),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildTabContent(isDesktop: false),
                                  const SizedBox(height: SkillShareSpacing.gutterLg),
                                  _buildSidebar(),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const CustomFooter(activePage: SkillShareNavPage.profile),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBannerCard(bool isDesktop) {
    final followButton = ElevatedButton(
      onPressed: _toggleFollow,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: _isFollowing
            ? SkillShareColors.lightSurface
            : SkillShareColors.lightPrimary,
        foregroundColor: _isFollowing
            ? SkillShareColors.lightPrimary
            : SkillShareColors.lightOnPrimary,
        side: _isFollowing
            ? const BorderSide(color: SkillShareColors.lightPrimary)
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SkillShareRadius.full),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: SkillShareSpacing.gutterLg,
          vertical: 12,
        ),
      ),
      child: Text(
        _isFollowing ? 'Following' : '+ Follow',
        style: SkillShareTextStyles.labelMd.copyWith(
          color: _isFollowing
              ? SkillShareColors.lightPrimary
              : SkillShareColors.lightOnPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(
        isDesktop ? SkillShareSpacing.gutterXl : SkillShareSpacing.gutterLg,
      ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SkillShareColors.lightPrimary,
                  borderRadius: BorderRadius.circular(SkillShareRadius.lg),
                ),
                child: Text(
                  'MV',
                  style: SkillShareTextStyles.headlineLg.copyWith(
                    color: SkillShareColors.lightOnPrimary,
                  ),
                ),
              ),
              const SizedBox(width: SkillShareSpacing.gutterLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: SkillShareSpacing.gutterSm,
                      runSpacing: SkillShareSpacing.gutterXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: const [
                        Text(
                          'Marco Villanueva',
                          style: SkillShareTextStyles.headlineLg,
                        ),
                        SkillSharePillTag(
                          label: 'Verified Pro',
                          icon: Icons.verified,
                          backgroundColor: SkillShareColors.successContainer,
                          textColor: SkillShareColors.onSuccessContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: SkillShareSpacing.gutterXs),
                    const Text(
                      'Cagayan de Oro · Licensed Site Construction Supervisor & Master Electrician',
                      style: SkillShareTextStyles.bodyMd,
                    ),
                    const SizedBox(height: SkillShareSpacing.gutterSm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 670),
                      child: Text(
                        'Licensed site construction supervisor with 11 years of hands-on experience managing residential builds, structural renovations, and multi-trade crews across Cagayan de Oro and Northern Mindanao.',
                        style: SkillShareTextStyles.bodyMd.copyWith(
                          color: SkillShareColors.lightOnSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop) ...[
                const SizedBox(width: SkillShareSpacing.gutterLg),
                followButton,
              ],
            ],
          ),
          if (!isDesktop) ...[
            const SizedBox(height: SkillShareSpacing.gutterMd),
            followButton,
          ],
          const SizedBox(height: SkillShareSpacing.gutterLg),
          const Divider(height: 1, color: SkillShareColors.lightOutlineVariant),
          const SizedBox(height: SkillShareSpacing.gutterMd),
          const Wrap(
            spacing: SkillShareSpacing.gutterSm,
            runSpacing: SkillShareSpacing.gutterSm,
            children: [
              SkillSharePillTag(
                label: 'Verified Email',
                backgroundColor: SkillShareColors.tagMintBg,
                textColor: SkillShareColors.tagMintText,
              ),
              SkillSharePillTag(
                label: 'Verified Phone',
                backgroundColor: SkillShareColors.tagMintBg,
                textColor: SkillShareColors.tagMintText,
              ),
              SkillSharePillTag(
                label: 'Site Supervision',
                backgroundColor: SkillShareColors.tagBlueBg,
                textColor: SkillShareColors.tagBlueText,
              ),
              SkillSharePillTag(
                label: 'Electrical',
                backgroundColor: SkillShareColors.tagRoseBg,
                textColor: SkillShareColors.tagRoseText,
              ),
              SkillSharePillTag(
                label: 'Plumbing',
                backgroundColor: SkillShareColors.tagBlueBg,
                textColor: SkillShareColors.tagBlueText,
              ),
              SkillSharePillTag(
                label: 'Residential',
                backgroundColor: SkillShareColors.tagMintBg,
                textColor: SkillShareColors.tagMintText,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent({required bool isDesktop}) {
    return SizedBox(
      height: isDesktop ? 460 : 520,
      child: TabBarView(
        controller: _tabController,
        children: [
          // About Tab
          SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(SkillShareSpacing.gutterXl),
              decoration: BoxDecoration(
                color: SkillShareColors.lightSurface,
                borderRadius: BorderRadius.circular(SkillShareRadius.lg),
                border: Border.all(color: SkillShareColors.lightOutlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Marco Villanueva',
                    style: SkillShareTextStyles.titleLg,
                  ),
                  const SizedBox(height: SkillShareSpacing.gutterMd),
                  const Text(
                    'Serving homeowners and commercial property managers across Cagayan de Oro since 2015. Every project includes upfront labor estimates, photo progress updates, and a 30-day workmanship guarantee.',
                    style: SkillShareTextStyles.bodyMd,
                  ),
                  const SizedBox(height: SkillShareSpacing.gutterLg),
                  const Text(
                    'Core Certifications',
                    style: SkillShareTextStyles.labelLg,
                  ),
                  const SizedBox(height: SkillShareSpacing.gutterSm),
                  ...[
                    'PRC Licensed Master Electrician & Site Safety Officer',
                    '11 years managing residential and light-commercial builds',
                    'Verified Government ID, Email, and Mobile Number on SkillShare',
                  ].map(
                    (cert) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 7, right: 10, left: 6),
                            child: Icon(
                              Icons.circle,
                              size: 5,
                              color: SkillShareColors.lightOnSurfaceVariant,
                            ),
                          ),
                          Expanded(
                            child: Text(cert, style: SkillShareTextStyles.bodyMd),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Jobs & Availability Tab
          SingleChildScrollView(
            child: Column(
              children: [
                _buildAvailabilityCard(
                  title: 'Site Construction Supervisor — Residential Build',
                  meta: 'Marco Villanueva · 4.9 ★ | 18 Impressions',
                  statusLabel: 'Active',
                  statusBg: SkillShareColors.successContainer,
                  statusFg: SkillShareColors.onSuccessContainer,
                  rate: '\$45 / hr',
                  location: 'Cagayan de Oro',
                  description:
                      'Full-scope residential supervision including structural framing inspection, electrical rough-in sign-off, and crew scheduling.',
                  tags: const [
                    SkillShareTag('Site Supervision', SkillShareTagStyle.mint),
                    SkillShareTag('Multi-Trade', SkillShareTagStyle.blue),
                    SkillShareTag('Safety', SkillShareTagStyle.rose),
                  ],
                  footerText: 'Updated 2 days ago',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          JobDetailsPage(job: sampleSkillShareJobs[1]),
                    ),
                  ),
                ),
                const SizedBox(height: SkillShareSpacing.gutterMd),
                _buildAvailabilityCard(
                  title: 'Panel Upgrade & Load Balancing Inspection',
                  meta: 'Marco Villanueva · 5.0 ★ | Completed',
                  statusLabel: 'Completed',
                  statusBg: SkillShareColors.tagBlueBg,
                  statusFg: SkillShareColors.tagBlueText,
                  rate: '\$180 Fixed',
                  location: 'Cagayan de Oro',
                  description:
                      'Diagnosed cross-circuit breaker trip, replaced main distribution lugs, and verified grounding resistance across 12 circuits.',
                  tags: const [
                    SkillShareTag('Electrical', SkillShareTagStyle.mint),
                    SkillShareTag('Breaker Panel', SkillShareTagStyle.blue),
                  ],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          JobDetailsPage(job: sampleSkillShareJobs[0]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCard({
    required String title,
    required String meta,
    required String statusLabel,
    required Color statusBg,
    required Color statusFg,
    required String rate,
    required String location,
    required String description,
    required List<SkillShareTag> tags,
    String? footerText,
    required VoidCallback onTap,
  }) {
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
                        Text(title, style: SkillShareTextStyles.titleLg),
                        const SizedBox(height: 4),
                        Text(meta, style: SkillShareTextStyles.bodySm),
                      ],
                    ),
                  ),
                  const SizedBox(width: SkillShareSpacing.gutterMd),
                  SkillSharePillTag(
                    label: statusLabel,
                    backgroundColor: statusBg,
                    textColor: statusFg,
                  ),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              Wrap(
                spacing: SkillShareSpacing.gutterLg,
                children: [
                  Text(rate, style: SkillShareTextStyles.bodySm),
                  Text(location, style: SkillShareTextStyles.bodySm),
                ],
              ),
              const SizedBox(height: SkillShareSpacing.gutterSm),
              Text(description, style: SkillShareTextStyles.bodyMd),
              const SizedBox(height: SkillShareSpacing.gutterMd),
              Wrap(
                spacing: SkillShareSpacing.gutterSm,
                runSpacing: SkillShareSpacing.gutterSm,
                children: tags
                    .map(
                      (t) => SkillSharePillTag(
                        label: t.label,
                        backgroundColor: t.backgroundColor,
                        textColor: t.textColor,
                      ),
                    )
                    .toList(),
              ),
              if (footerText != null) ...[
                const SizedBox(height: SkillShareSpacing.gutterSm),
                Text(footerText, style: SkillShareTextStyles.labelSm),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pro Performance Card
        Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pro Performance', style: SkillShareTextStyles.titleMd),
              const SizedBox(height: SkillShareSpacing.gutterMd),
              Row(
                children: [
                  Expanded(
                    child: _PerfStatBox(
                      value: '100%',
                      label: 'Match',
                      valueColor: SkillShareColors.lightPrimary,
                    ),
                  ),
                  const SizedBox(width: SkillShareSpacing.gutterSm),
                  const Expanded(
                    child: _PerfStatBox(
                      value: '4.9',
                      label: 'Rating',
                      valueColor: SkillShareColors.lightOnSurface,
                    ),
                  ),
                  const SizedBox(width: SkillShareSpacing.gutterSm),
                  const Expanded(
                    child: _PerfStatBox(
                      value: '11 Yrs',
                      label: 'Exp',
                      valueColor: SkillShareColors.lightOnSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: SkillShareSpacing.gutterLg),

        // Advertisement Placeholder Card
        Container(
          constraints: const BoxConstraints(minHeight: 240),
          padding: const EdgeInsets.all(SkillShareSpacing.gutterXl),
          decoration: BoxDecoration(
            color: SkillShareColors.lightSurfaceContainerHigh,
            borderRadius: BorderRadius.circular(SkillShareRadius.lg),
            border: Border.all(color: SkillShareColors.lightOutlineVariant),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Advertisement', style: SkillShareTextStyles.labelMd),
              SizedBox(height: SkillShareSpacing.gutterXs),
              Text(
                'Local Hardware & Tool Supply Partner',
                style: SkillShareTextStyles.bodySm,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PerfStatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _PerfStatBox({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: SkillShareSpacing.gutterSm,
        horizontal: SkillShareSpacing.gutterXs,
      ),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurfaceContainerLow,
        borderRadius: BorderRadius.circular(SkillShareRadius.md),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: SkillShareTextStyles.titleLg.copyWith(color: valueColor),
          ),
          const SizedBox(height: 2),
          Text(label, style: SkillShareTextStyles.labelSm),
        ],
      ),
    );
  }
}
