import 'package:flutter/material.dart';

import '../navigation/app_tabs.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

import 'announcements_screen.dart';
import 'campus_info_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';

class MainShell extends StatefulWidget {
  final String uid;
  final String userEmail;
  final AuthServiceBase authService;
  final ProfileServiceBase profileService;

  const MainShell({
    super.key,
    this.initialIndex = AppTabs.home,
    required this.uid,
    required this.userEmail,
    required this.authService,
    required this.profileService,
  });

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  void _go(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onNavigate: _go),

          const ScheduleScreen(),

          const AnnouncementsScreen(),

          const CampusInfoScreen(),

          ProfileScreen(
            uid: widget.uid,
            fallbackEmail: widget.userEmail,
            authService: widget.authService,
            profileService: widget.profileService,
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Campus',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
