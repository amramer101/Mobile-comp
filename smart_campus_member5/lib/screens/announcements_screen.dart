import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

/// PLACEHOLDER - Member 2 (Realtime Database) replaces this.
/// Keep the class name `AnnouncementsScreen`.
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Announcements',
      icon: Icons.campaign_rounded,
      owner: 'Member 2',
      todo: 'Live announcements list from Firebase Realtime Database.',
    );
  }
}
