import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../screens/client_profile_screen.dart';
import '../screens/worker_profile_screen.dart';

enum SkillShareNavPage {
  jobs,
  profile,
  details,
  admin,
  workerDashboard,
  aiChat,
  login,
}

/// Reusable colored pill tag matching tag-mint-bg, tag-blue-bg, tag-rose-bg.
class SkillSharePillTag extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;

  const SkillSharePillTag({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SkillShareSpacing.gutterMd,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(SkillShareRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: SkillShareTextStyles.labelSm.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}

/// Shared top navigation bar replicating the SkillShare HTML header.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final SkillShareNavPage activePage;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final String? searchHint;
  final VoidCallback? onOpenMobileFilters;
  final String? titleOverride;
  final bool showUserActions;

  const CustomAppBar({
    super.key,
    required this.activePage,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.searchHint,
    this.onOpenMobileFilters,
    this.titleOverride,
    this.showUserActions = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  void _navigateTo(BuildContext context, SkillShareNavPage target, {Object? args}) {
    if (target == activePage && args == null) return;
    final auth = context.read<AuthProvider>();
    if (target == SkillShareNavPage.admin &&
        (!auth.isAuthenticated || auth.userRole != 'admin')) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Access Denied. Admins only.'),
            backgroundColor: SkillShareColors.lightError,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final routeName = switch (target) {
      SkillShareNavPage.jobs => '/jobs',
      SkillShareNavPage.profile => '/profile',
      SkillShareNavPage.details => '/job-details',
      SkillShareNavPage.admin => '/admin',
      SkillShareNavPage.workerDashboard => '/worker-dashboard',
      SkillShareNavPage.aiChat => '/ai-chat',
      SkillShareNavPage.login => '/login',
    };
    final role = auth.userRole;
    Navigator.popUntil(context, (route) => route.isFirst);
    final isRootPage = (target == SkillShareNavPage.jobs &&
            role != 'admin' &&
            role != 'worker' &&
            args == null) ||
        (target == SkillShareNavPage.workerDashboard &&
            role == 'worker' &&
            args == null) ||
        (target == SkillShareNavPage.admin && role == 'admin' && args == null);
    if (!isRootPage) {
      Navigator.pushNamed(context, routeName, arguments: args);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isLoggedIn = auth.isAuthenticated && showUserActions;
    final isAdmin = auth.isAuthenticated && auth.userRole == 'admin';

    final displayName = activePage == SkillShareNavPage.admin
        ? 'Admin'
        : (auth.userName != null && auth.userName!.isNotEmpty
            ? auth.userName!
            : 'Google User');
    final initials = displayName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    final effectiveHint = searchHint ??
        (activePage == SkillShareNavPage.admin
            ? 'Search job postings or clients...'
            : 'Search open jobs, trades, or locations...');

    return Material(
      color: SkillShareColors.lightSurface,
      child: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: SkillShareColors.lightSurface,
          border: Border(
            bottom: BorderSide(
              color: SkillShareColors.lightOutlineVariant,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final showDesktopNav = width >= 840 && isLoggedIn;
                  final showSearchBar = width >= 1100 && isLoggedIn;
                  final showSupport = width >= 480 && isLoggedIn;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SkillShareSpacing.gutterLg,
                    ),
                    child: Row(
                      children: [
                        if (onOpenMobileFilters != null && width < 960) ...[
                          IconButton(
                            tooltip: 'Filters',
                            onPressed: onOpenMobileFilters,
                            icon: const Icon(
                              Icons.tune_rounded,
                              color: SkillShareColors.lightPrimary,
                            ),
                          ),
                          const SizedBox(width: SkillShareSpacing.gutterXs),
                        ],
                        // Brand Logo / Page Title
                        InkWell(
                          onTap: isLoggedIn
                              ? () => _navigateTo(context, SkillShareNavPage.jobs)
                              : null,
                          borderRadius: BorderRadius.circular(SkillShareRadius.sm),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  '/',
                                  style: TextStyle(
                                    fontFamily: SkillShareTextStyles.displayFont,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: SkillShareColors.brandCoral,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  titleOverride ?? 'SKILLSHARE',
                                  style: const TextStyle(
                                    fontFamily: SkillShareTextStyles.displayFont,
                                    fontSize: 20,
                                    letterSpacing: -0.3,
                                    fontWeight: FontWeight.w700,
                                    color: SkillShareColors.lightOnSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (showDesktopNav) ...[
                          const SizedBox(width: SkillShareSpacing.gutterXl),
                          _NavLink(
                            label: 'Jobs',
                            isActive: activePage == SkillShareNavPage.jobs,
                            onTap: () => _navigateTo(context, SkillShareNavPage.jobs),
                          ),
                          const SizedBox(width: SkillShareSpacing.gutterLg),
                          _NavLink(
                            label: 'Local Pros',
                            isActive: activePage == SkillShareNavPage.profile,
                            onTap: () =>
                                _navigateTo(context, SkillShareNavPage.profile),
                          ),
                          const SizedBox(width: SkillShareSpacing.gutterLg),
                          _NavLink(
                            label: 'Job Details',
                            isActive: activePage == SkillShareNavPage.details,
                            onTap: () =>
                                _navigateTo(context, SkillShareNavPage.details),
                          ),
                          if (isAdmin) ...[
                            const SizedBox(width: SkillShareSpacing.gutterLg),
                            _NavLink(
                              label: 'Admin Portal',
                              isActive: activePage == SkillShareNavPage.admin,
                              onTap: () =>
                                  _navigateTo(context, SkillShareNavPage.admin),
                            ),
                          ],
                        ],

                        if (showSearchBar) ...[
                          const SizedBox(width: SkillShareSpacing.gutterLg),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 400),
                                child: _HeaderSearchPill(
                                  controller: searchController,
                                  hintText: effectiveHint,
                                  onChanged: onSearchChanged,
                                  onSubmitted: (query) {
                                    if (onSearchSubmitted != null) {
                                      onSearchSubmitted!(query);
                                    } else {
                                      _navigateTo(
                                        context,
                                        SkillShareNavPage.jobs,
                                        args: query,
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),

                        if (showSupport) ...[
                          const SizedBox(width: SkillShareSpacing.gutterMd),
                          PopupMenuButton<String>(
                            tooltip: 'Support options',
                            offset: const Offset(0, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(SkillShareRadius.md),
                              side: const BorderSide(
                                color: SkillShareColors.lightOutlineVariant,
                              ),
                            ),
                            onSelected: (value) {
                              if (value == 'ai_assistant') {
                                Navigator.pushNamed(context, '/ai-chat');
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem<String>(
                                value: 'ai_assistant',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.smart_toy_outlined,
                                      size: 18,
                                      color: SkillShareColors.brandCoral,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'AI Assistant',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: SkillShareColors.lightOnSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.support_agent_outlined,
                                    size: 18,
                                    color: SkillShareColors.lightOnSurface,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Support',
                                    style: SkillShareTextStyles.labelMd.copyWith(
                                      color: SkillShareColors.lightOnSurface,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.expand_more,
                                    size: 16,
                                    color: SkillShareColors.lightOnSurface,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        if (isLoggedIn) ...[
                          const SizedBox(width: SkillShareSpacing.gutterSm),
                          // User Avatar Pill Button
                          PopupMenuButton<String>(
                            tooltip: 'Account menu',
                            offset: const Offset(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(SkillShareRadius.md),
                              side: const BorderSide(
                                color: SkillShareColors.lightOutlineVariant,
                              ),
                            ),
                            onSelected: (value) async {
                              if (value == 'profile') {
                                if (auth.userRole == 'client') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ClientProfileScreen(),
                                    ),
                                  );
                                } else if (auth.userRole == 'worker') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => WorkerProfileScreen(
                                        worker: {
                                          'userId': {
                                            'name': displayName,
                                            '_id': auth.userId,
                                          },
                                          'roleTitle': 'Professional',
                                          'match': 100,
                                          'skills': const [
                                            'Verified Email',
                                            'Verified Phone',
                                          ],
                                        },
                                        isOwnProfile: true,
                                      ),
                                    ),
                                  );
                                } else {
                                  _navigateTo(context, SkillShareNavPage.profile);
                                }
                              } else if (value == 'worker_dashboard') {
                                _navigateTo(
                                  context,
                                  SkillShareNavPage.workerDashboard,
                                );
                              } else if (value == 'admin') {
                                _navigateTo(context, SkillShareNavPage.admin);
                              } else if (value == 'ai_assistant') {
                                Navigator.pushNamed(context, '/ai-chat');
                              } else if (value == 'logout') {
                                await context.read<AuthProvider>().logout();
                                if (context.mounted) {
                                  Navigator.popUntil(context, (r) => r.isFirst);
                                }
                              }
                            },
                            itemBuilder: (_) {
                              final role = auth.userRole;
                              if (role == 'admin') {
                                return const [
                                  PopupMenuItem(
                                    value: 'admin',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.admin_panel_settings_outlined,
                                          size: 18,
                                          color: SkillShareColors.lightPrimary,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Admin Portal'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuDivider(),
                                  PopupMenuItem(
                                    value: 'logout',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.logout,
                                          size: 18,
                                          color: SkillShareColors.lightError,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Logout',
                                          style: TextStyle(
                                            color: SkillShareColors.lightError,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ];
                              }
                              if (role == 'worker') {
                                return const [
                                  PopupMenuItem(
                                    value: 'profile',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.person_outline,
                                          size: 18,
                                          color: SkillShareColors.lightPrimary,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Pro Profile'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'worker_dashboard',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.dashboard_outlined,
                                          size: 18,
                                          color: SkillShareColors.lightPrimary,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Worker Dashboard'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'ai_assistant',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.smart_toy_outlined,
                                          size: 18,
                                          color: SkillShareColors.brandCoral,
                                        ),
                                        SizedBox(width: 8),
                                        Text('AI Assistant'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuDivider(),
                                  PopupMenuItem(
                                    value: 'logout',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.logout,
                                          size: 18,
                                          color: SkillShareColors.lightError,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Logout',
                                          style: TextStyle(
                                            color: SkillShareColors.lightError,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ];
                              }
                              // Client (and default non-worker/non-admin) menu
                              return const [
                                PopupMenuItem(
                                  value: 'profile',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.person_outline,
                                        size: 18,
                                        color: SkillShareColors.lightPrimary,
                                      ),
                                      SizedBox(width: 8),
                                      Text('My Profile'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'ai_assistant',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.smart_toy_outlined,
                                        size: 18,
                                        color: SkillShareColors.brandCoral,
                                      ),
                                      SizedBox(width: 8),
                                      Text('AI Assistant'),
                                    ],
                                  ),
                                ),
                                PopupMenuDivider(),
                                PopupMenuItem(
                                  value: 'logout',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.logout,
                                        size: 18,
                                        color: SkillShareColors.lightError,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Logout',
                                        style: TextStyle(
                                          color: SkillShareColors.lightError,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ];
                            },
                            child: Container(
                              padding: const EdgeInsets.only(
                                left: 6,
                                right: SkillShareSpacing.gutterMd,
                                top: 4,
                                bottom: 4,
                              ),
                              decoration: BoxDecoration(
                                color: SkillShareColors.lightSurface,
                                borderRadius: BorderRadius.circular(
                                  SkillShareRadius.full,
                                ),
                                border: Border.all(
                                  color: SkillShareColors.lightPrimary,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: SkillShareColors.lightPrimary,
                                    child: Text(
                                      initials.isEmpty ? 'U' : initials,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: SkillShareColors.lightOnPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    displayName,
                                    style: SkillShareTextStyles.labelMd.copyWith(
                                      color: SkillShareColors.lightPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        if (!showDesktopNav && isLoggedIn) ...[
                          const SizedBox(width: SkillShareSpacing.gutterSm),
                          PopupMenuButton<SkillShareNavPage>(
                            tooltip: 'Navigate',
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: SkillShareColors.lightOnSurface,
                            ),
                            onSelected: (page) {
                              if (page == SkillShareNavPage.aiChat) {
                                Navigator.pushNamed(context, '/ai-chat');
                              } else {
                                _navigateTo(context, page);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: SkillShareNavPage.jobs,
                                child: Text('Jobs'),
                              ),
                              if (auth.userRole == 'worker')
                                const PopupMenuItem(
                                  value: SkillShareNavPage.workerDashboard,
                                  child: Text('Worker Dashboard'),
                                ),
                              const PopupMenuItem(
                                value: SkillShareNavPage.profile,
                                child: Text('Local Pros'),
                              ),
                              const PopupMenuItem(
                                value: SkillShareNavPage.details,
                                child: Text('Job Details'),
                              ),
                              if (isAdmin)
                                const PopupMenuItem(
                                  value: SkillShareNavPage.admin,
                                  child: Text('Admin Portal'),
                                ),
                              const PopupMenuItem(
                                value: SkillShareNavPage.aiChat,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.smart_toy_outlined,
                                      size: 18,
                                      color: SkillShareColors.brandCoral,
                                    ),
                                    SizedBox(width: 8),
                                    Text('AI Assistant'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SkillShareRadius.sm),
      child: Container(
        padding: const EdgeInsets.only(bottom: 4, top: 4),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? SkillShareColors.lightPrimary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: SkillShareTextStyles.labelLg.copyWith(
            color: isActive
                ? SkillShareColors.lightPrimary
                : SkillShareColors.lightOnSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _HeaderSearchPill extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String> onSubmitted;

  const _HeaderSearchPill({
    this.controller,
    required this.hintText,
    this.onChanged,
    required this.onSubmitted,
  });

  @override
  State<_HeaderSearchPill> createState() => _HeaderSearchPillState();
}

class _HeaderSearchPillState extends State<_HeaderSearchPill> {
  late final TextEditingController _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController();
  }

  @override
  void dispose() {
    _internalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.only(left: 16, right: 6),
      decoration: BoxDecoration(
        color: SkillShareColors.lightSurface,
        borderRadius: BorderRadius.circular(SkillShareRadius.full),
        border: Border.all(color: SkillShareColors.lightOutlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search,
            size: 18,
            color: SkillShareColors.lightOnSurfaceVariant,
          ),
          const SizedBox(width: SkillShareSpacing.gutterSm),
          Expanded(
            child: TextField(
              controller: _effectiveController,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: SkillShareTextStyles.bodySm.copyWith(
                color: SkillShareColors.lightOnSurface,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: SkillShareTextStyles.bodySm.copyWith(
                  color: SkillShareColors.lightOnSurfaceVariant,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: SkillShareSpacing.gutterSm),
          ElevatedButton(
            onPressed: () => widget.onSubmitted(_effectiveController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: SkillShareColors.lightPrimary,
              foregroundColor: SkillShareColors.lightOnPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: SkillShareSpacing.gutterMd,
                vertical: 8,
              ),
              minimumSize: const Size(0, 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SkillShareRadius.full),
              ),
            ),
            child: Text(
              'Search',
              style: SkillShareTextStyles.labelMd.copyWith(
                color: SkillShareColors.lightOnPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
