import 'package:flutter/material.dart';
import '../navigation/app_tabs.dart';
import '../theme/app_colors.dart';
import '../widgets/feature_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Switches the bottom-bar tab (provided by MainShell).
  final ValueChanged<int> onNavigate;

  static const _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];

  String _today() {
    final n = DateTime.now();
    return '${_days[n.weekday - 1]}, ${n.day} ${_months[n.month - 1]} ${n.year}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Campus'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Banner(date: _today()),
          const SizedBox(height: 24),
          Text('Quick access', style: text.titleLarge),
          const SizedBox(height: 12),
          _QuickAccess(onNavigate: onNavigate),
          const SizedBox(height: 24),
          const _OfflineNote(),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.date});
  final String date;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.school_rounded, size: 36, color: cs.onPrimary),
          const SizedBox(height: 14),
          // TODO(Member 1): show the signed-in user's name here.
          Text(
            'Welcome back',
            style: text.headlineSmall?.copyWith(color: cs.onPrimary),
          ),
          const SizedBox(height: 4),
          Text(date, style: text.bodyLarge?.copyWith(color: cs.onPrimary)),
        ],
      ),
    );
  }
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      FeatureTile(
        icon: Icons.calendar_month_rounded,
        title: 'Schedule',
        subtitle: 'Your classes, even offline',
        accent: AppColors.indigo,
        onTap: () => onNavigate(AppTabs.schedule),
      ),
      FeatureTile(
        icon: Icons.campaign_rounded,
        title: 'Announcements',
        subtitle: 'Live campus news',
        accent: AppColors.coral,
        onTap: () => onNavigate(AppTabs.announcements),
      ),
      FeatureTile(
        icon: Icons.explore_rounded,
        title: 'Campus Info',
        subtitle: 'Current info for today',
        accent: AppColors.teal,
        onTap: () => onNavigate(AppTabs.campusInfo),
      ),
      FeatureTile(
        icon: Icons.person_rounded,
        title: 'Profile',
        subtitle: 'Your name and photo',
        accent: AppColors.pink,
        onTap: () => onNavigate(AppTabs.profile),
      ),
    ];

    // Two columns on normal screens, one column when the font is enlarged or
    // the screen is narrow, so text always has room to grow.
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final twoColumns = constraints.maxWidth >= 340 && scale <= 1.3;
        final tileWidth = twoColumns
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tile in tiles) SizedBox(width: tileWidth, child: tile),
          ],
        );
      },
    );
  }
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.airplanemode_active_rounded, color: cs.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Your class schedule is saved on this device, so it keeps '
                'working even without an internet connection.',
                style: text.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
