import 'package:flutter/material.dart';
import '../navigation/app_routes.dart';
import '../widgets/placeholder_screen.dart';

/// PLACEHOLDER - Member 1 (Auth & Firestore profile) replaces this.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Profile',
      icon: Icons.person_rounded,
      owner: 'Member 1',
      todo: 'View/edit name and photo URL, initials fallback, log out.',
      child: OutlinedButton.icon(
        onPressed: () => Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        ),
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Log out (temporary)'),
      ),
    );
  }
}
