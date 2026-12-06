import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

/// PLACEHOLDER - Member 4 (REST API) replaces this.
class CampusInfoScreen extends StatelessWidget {
  const CampusInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Campus Info',
      icon: Icons.explore_rounded,
      owner: 'Member 4',
      todo: 'Live data from a public REST API with loading and error states.',
    );
  }
}
