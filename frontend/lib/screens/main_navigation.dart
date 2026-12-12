import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'home_screen.dart';
import 'match_screen.dart';
import 'chat_placeholder_screen.dart';
import 'worker_profile_screen.dart'; 

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Mock data for the logged-in user's profile
  final Map<String, dynamic> myProfileData = {
    'userId': {'name': 'John Doe'},
    'roleTitle': 'Client',
    'match': 100,
    'skills': ['Verified Email', 'Verified Phone'],
  };

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const MatchScreen(),
      const ChatPlaceholderScreen(),
      // PASS isOwnProfile: TRUE HERE
      WorkerProfileScreen(worker: myProfileData, isOwnProfile: true), 
    ];

    return Scaffold(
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
          // MODERN ROUNDED ICONS
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), 
              activeIcon: Icon(Icons.home_rounded), 
              label: 'Home'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.work_outline_rounded), 
              activeIcon: Icon(Icons.work_rounded), 
              label: 'Jobs'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded), 
              activeIcon: Icon(Icons.chat_bubble_rounded), 
              label: 'Chat'
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded), 
              activeIcon: Icon(Icons.person_rounded), 
              label: 'Profile'
            ),
          ],
        ),
      ),
    );
  }
}