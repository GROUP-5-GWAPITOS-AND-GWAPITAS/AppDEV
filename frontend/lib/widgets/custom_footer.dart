import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import 'custom_app_bar.dart';

/// Shared dark blue footer (bg-footer-bg #1D253E) matching the HTML design.
class CustomFooter extends StatelessWidget {
  final SkillShareNavPage? activePage;

  const CustomFooter({super.key, this.activePage});

  void _go(BuildContext context, SkillShareNavPage page, String route) {
    if (activePage == page) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;
    final role = auth.userRole;
    Navigator.popUntil(context, (r) => r.isFirst);
    final isRootPage =
        (page == SkillShareNavPage.jobs && role != 'admin' && role != 'worker') ||
            (page == SkillShareNavPage.workerDashboard && role == 'worker') ||
            (page == SkillShareNavPage.admin && role == 'admin');
    if (!isRootPage) {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAuthenticated && auth.userRole == 'admin';

    return Container(
      width: double.infinity,
      color: SkillShareColors.footerBg,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SkillShareSpacing.gutterXl,
              vertical: SkillShareSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 768;

                    final brandColumn = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '/',
                              style: TextStyle(
                                fontFamily: SkillShareTextStyles.displayFont,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: SkillShareColors.brandCoral,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'SKILLSHARE',
                              style: TextStyle(
                                fontFamily: SkillShareTextStyles.displayFont,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: SkillShareColors.onFooter,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: SkillShareSpacing.gutterMd),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            'Connecting homeowners and businesses with verified local tradespeople for fast, reliable repairs.',
                            style: SkillShareTextStyles.bodySm.copyWith(
                              color: SkillShareColors.footerMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: SkillShareSpacing.gutterMd),
                        Text(
                          'Follow Us',
                          style: SkillShareTextStyles.labelSm.copyWith(
                            color: SkillShareColors.onFooter,
                          ),
                        ),
                        const SizedBox(height: SkillShareSpacing.gutterSm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _SocialPill(label: 'f'),
                            const SizedBox(width: SkillShareSpacing.gutterSm),
                            _SocialPill(label: 'X'),
                            const SizedBox(width: SkillShareSpacing.gutterSm),
                            _SocialPill(label: 'in'),
                          ],
                        ),
                      ],
                    );

                    final homeColumn = _FooterLinkColumn(
                      title: 'Home',
                      links: [
                        _FooterLinkItem(
                          label: 'Browse Jobs',
                          onTap: () => _go(context, SkillShareNavPage.jobs, '/jobs'),
                        ),
                        _FooterLinkItem(
                          label: 'Local Pros',
                          onTap: () =>
                              _go(context, SkillShareNavPage.profile, '/profile'),
                        ),
                        _FooterLinkItem(
                          label: 'Trending Repairs',
                          onTap: () => _go(
                            context,
                            SkillShareNavPage.details,
                            '/job-details',
                          ),
                        ),
                        if (isAdmin)
                          _FooterLinkItem(
                            label: 'Admin Portal',
                            onTap: () =>
                                _go(context, SkillShareNavPage.admin, '/admin'),
                          ),
                      ],
                    );

                    final aboutColumn = _FooterLinkColumn(
                      title: 'About',
                      links: [
                        _FooterLinkItem(label: 'About SkillShare', onTap: () {}),
                        _FooterLinkItem(
                          label: 'Work | Match Verification',
                          onTap: () {},
                        ),
                        _FooterLinkItem(label: 'Contact Support', onTap: () {}),
                      ],
                    );

                    final infoColumn = _FooterLinkColumn(
                      title: 'Information',
                      links: [
                        _FooterLinkItem(label: 'FAQ', onTap: () {}),
                        _FooterLinkItem(label: 'Terms of Use', onTap: () {}),
                        _FooterLinkItem(label: 'Privacy Policy', onTap: () {}),
                      ],
                    );

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 4, child: brandColumn),
                          const SizedBox(width: SkillShareSpacing.gutterXl),
                          Expanded(flex: 2, child: homeColumn),
                          const SizedBox(width: SkillShareSpacing.gutterLg),
                          Expanded(flex: 3, child: aboutColumn),
                          const SizedBox(width: SkillShareSpacing.gutterLg),
                          Expanded(flex: 3, child: infoColumn),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        brandColumn,
                        const SizedBox(height: SkillShareSpacing.gutterXl),
                        Wrap(
                          spacing: SkillShareSpacing.gutterXl,
                          runSpacing: SkillShareSpacing.gutterLg,
                          children: [
                            homeColumn,
                            aboutColumn,
                            infoColumn,
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: SkillShareSpacing.gutterXl),
                Divider(
                  height: 1,
                  color: SkillShareColors.footerMuted.withOpacity(0.2),
                ),
                const SizedBox(height: SkillShareSpacing.gutterLg),
                Text(
                  '© 2026 SKILLSHARE | WORK MATCH. All Rights Reserved.',
                  textAlign: TextAlign.center,
                  style: SkillShareTextStyles.labelSm.copyWith(
                    color: SkillShareColors.footerMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialPill extends StatelessWidget {
  final String label;

  const _SocialPill({required this.label});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAuthenticated && auth.userRole == 'admin';

    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: SkillShareColors.onFooter.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: SkillShareTextStyles.labelSm.copyWith(
          color: SkillShareColors.onFooter,
        ),
      ),
    );
  }
}

class _FooterLinkItem {
  final String label;
  final VoidCallback onTap;

  const _FooterLinkItem({required this.label, required this.onTap});
}

class _FooterLinkColumn extends StatelessWidget {
  final String title;
  final List<_FooterLinkItem> links;

  const _FooterLinkColumn({required this.title, required this.links});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: SkillShareTextStyles.labelLg.copyWith(
            color: SkillShareColors.onFooter,
          ),
        ),
        const SizedBox(height: SkillShareSpacing.gutterSm),
        ...links.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: SkillShareSpacing.gutterSm),
            child: InkWell(
              onTap: item.onTap,
              child: Text(
                item.label,
                style: SkillShareTextStyles.bodySm.copyWith(
                  color: SkillShareColors.footerMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
