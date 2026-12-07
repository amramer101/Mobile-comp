import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

/// PLACEHOLDER - Member 3 (Hive + SharedPreferences) replaces this.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Schedule',
      icon: Icons.calendar_month_rounded,
      owner: 'Member 3',
      todo: 'Offline class schedule with Hive: add, edit, delete.',
    );
  }
}
