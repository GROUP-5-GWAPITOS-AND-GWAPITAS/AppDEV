import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'admin_page.dart';
import 'ai_chat_page.dart';
import 'chat_placeholder_screen.dart';
import 'client_profile_screen.dart';
import 'home_screen.dart';
import 'match_screen.dart';
import 'worker_dashboard_page.dart';
import 'worker_profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final displayName = (auth.userName != null && auth.userName!.isNotEmpty)
        ? auth.userName!
        : 'SkillsShare User';
    final displayRole = (auth.userRole != null && auth.userRole!.isNotEmpty)
        ? '${auth.userRole![0].toUpperCase()}${auth.userRole!.substring(1)}'
        : 'Client';

    final Map<String, dynamic> myProfileData = {
      'userId': {'name': displayName, '_id': auth.userId},
      'roleTitle': displayRole,
      'match': 100,
      'skills': ['Verified Email', 'Verified Phone'],
    };

    final Widget profileTabScreen = auth.userRole == 'client'
        ? const ClientProfileScreen()
        : WorkerProfileScreen(worker: myProfileData, isOwnProfile: true);

    final screens = [
      HomeScreen(onProfileTap: () => setState(() => _currentIndex = 3)),
      const MatchScreen(),
      const ChatPlaceholderScreen(),
      profileTabScreen,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;

        if (!isDesktop) {
          return Scaffold(
            backgroundColor: bgBackground,
            body: screens[_currentIndex],
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: outlineVariant, width: 1)),
              ),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                selectedItemColor: primaryNavy,
                unselectedItemColor: onSurfaceVariant,
                type: BottomNavigationBarType.fixed,
                backgroundColor: surfaceWhite,
                onTap: (index) => setState(() => _currentIndex = index),
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.work_outline_rounded),
                    activeIcon: Icon(Icons.work_rounded),
                    label: 'Jobs',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.chat_bubble_outline_rounded),
                    activeIcon: Icon(Icons.chat_bubble_rounded),
                    label: 'Chat',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          );
        }

        // Desktop / Web Layout with NavigationRail + Top-Right Avatar Dropdown
        return Scaffold(
          backgroundColor: desktopOuterGrey,
          body: Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: surfaceWhite,
                  border: Border(right: BorderSide(color: outlineVariant, width: 1)),
                ),
                child: NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (index) => setState(() => _currentIndex = index),
                  backgroundColor: surfaceWhite,
                  extended: constraints.maxWidth >= 1100,
                  indicatorColor: accentOrangeSoft,
                  selectedIconTheme: const IconThemeData(color: accentOrange),
                  unselectedIconTheme: const IconThemeData(color: onSurfaceVariant),
                  selectedLabelTextStyle: const TextStyle(
                    color: primaryNavy,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: primaryNavy,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              "S",
                              style: TextStyle(
                                color: surfaceWhite,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        if (constraints.maxWidth >= 1100) ...[
                          const SizedBox(width: 10),
                          const Text(
                            "SkillsShare",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.work_outline_rounded),
                      selectedIcon: Icon(Icons.work_rounded),
                      label: Text('Jobs'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.chat_bubble_outline_rounded),
                      selectedIcon: Icon(Icons.chat_bubble_rounded),
                      label: Text('Chat'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profile'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    // Desktop Top Bar with Profile Avatar + Logout Dropdown
                    Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: const BoxDecoration(
                        color: surfaceWhite,
                        border: Border(bottom: BorderSide(color: outlineVariant, width: 1)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: primaryNavy,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 12),
                          PopupMenuButton<String>(
                            tooltip: 'Account menu',
                            offset: const Offset(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: outlineVariant),
                            ),
                            onSelected: (value) {
                              if (value == 'profile') {
                                if (auth.userRole == 'client') {
                                  setState(() => _currentIndex = 3);
                                } else if (auth.userRole == 'worker') {
                                  setState(() => _currentIndex = 3);
                                } else {
                                  setState(() => _currentIndex = 3);
                                }
                              } else if (value == 'worker_dashboard') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const WorkerDashboardPage(),
                                  ),
                                );
                              } else if (value == 'admin') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AdminPage(),
                                  ),
                                );
                              } else if (value == 'ai_assistant') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AiChatPage(),
                                  ),
                                );
                              } else if (value == 'logout') {
                                _handleLogout();
                              }
                            },
                            itemBuilder: (context) {
                              final role = auth.userRole;
                              return [
                                PopupMenuItem<String>(
                                  enabled: false,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: primaryNavy,
                                        ),
                                      ),
                                      Text(
                                        displayRole,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const PopupMenuDivider(),
                                if (role == 'admin') ...[
                                  const PopupMenuItem<String>(
                                    value: 'admin',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.admin_panel_settings_outlined,
                                          size: 18,
                                          color: primaryNavy,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Admin Portal'),
                                      ],
                                    ),
                                  ),
                                ] else if (role == 'worker') ...[
                                  const PopupMenuItem<String>(
                                    value: 'profile',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.person_outline_rounded,
                                          size: 18,
                                          color: primaryNavy,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Pro Profile'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'worker_dashboard',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.dashboard_outlined,
                                          size: 18,
                                          color: primaryNavy,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Worker Dashboard'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'ai_assistant',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.smart_toy_outlined,
                                          size: 18,
                                          color: accentOrange,
                                        ),
                                        SizedBox(width: 10),
                                        Text('AI Assistant'),
                                      ],
                                    ),
                                  ),
                                ] else ...[
                                  const PopupMenuItem<String>(
                                    value: 'profile',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.person_outline_rounded,
                                          size: 18,
                                          color: primaryNavy,
                                        ),
                                        SizedBox(width: 10),
                                        Text('My Profile'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem<String>(
                                    value: 'ai_assistant',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.smart_toy_outlined,
                                          size: 18,
                                          color: accentOrange,
                                        ),
                                        SizedBox(width: 10),
                                        Text('AI Assistant'),
                                      ],
                                    ),
                                  ),
                                ],
                                const PopupMenuDivider(),
                                const PopupMenuItem<String>(
                                  value: 'logout',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.logout_rounded,
                                        size: 18,
                                        color: errorColor,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Logout',
                                        style: TextStyle(
                                          color: errorColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ];
                            },
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: primaryContainer,
                                  child: Text(
                                    displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                    style: const TextStyle(
                                      color: primaryNavy,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.keyboard_arrow_down_rounded, color: onSurfaceVariant),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: screens[_currentIndex]),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
