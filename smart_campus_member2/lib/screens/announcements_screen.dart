import 'package:flutter/material.dart';
import '../models/announcement_model.dart';
import '../services/announcement_service.dart';
import '../widgets/announcement_card.dart';
import '../widgets/announcement_form_dialog.dart';

/// Displays real-time university announcements from Firebase Realtime Database.
class AnnouncementsScreen extends StatefulWidget {
  final AnnouncementServiceBase service;
  final bool isEmulatorMode;

  const AnnouncementsScreen({
    super.key,
    this.service = const FirebaseAnnouncementService(),
    this.isEmulatorMode = false,
  });

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  late Stream<List<Announcement>> _announcementsStream;

  @override
  void initState() {
    super.initState();
    _announcementsStream = widget.service.watchAnnouncements();
  }

  void _resubscribe() {
    setState(() {
      _announcementsStream = widget.service.watchAnnouncements();
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openCreateDialog() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AnnouncementFormDialog(
        onSubmit: (title, body) => widget.service.createAnnouncement(
          title: title,
          body: body,
        ),
      ),
    );
    if (saved == true) {
      _showSnackBar('Announcement published.');
    }
  }

  Future<void> _openEditDialog(Announcement announcement) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AnnouncementFormDialog(
        existing: announcement,
        onSubmit: (title, body) => widget.service.updateAnnouncement(
          id: announcement.id,
          title: title,
          body: body,
        ),
      ),
    );
    if (saved == true) {
      _showSnackBar('Announcement updated.');
    }
  }

  Future<void> _confirmDelete(Announcement announcement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Delete announcement?'),
          content: Text(
            'Remove "${announcement.title}" from the university announcements feed?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    try {
      await widget.service.deleteAnnouncement(announcement.id);
      _showSnackBar('Announcement deleted.');
    } on AnnouncementException catch (error) {
      _showSnackBar(error.message);
    } catch (_) {
      _showSnackBar('Unable to delete announcement. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        actions: [
          IconButton(
            tooltip: 'Publish announcement',
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Announcement'),
      ),
      body: SafeArea(
        child: StreamBuilder<List<Announcement>>(
          stream: _announcementsStream,
          builder: (context, snapshot) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              children: [
                Text(
                  'CAMPUS ANNOUNCEMENTS',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Alexandria University',
                  style: theme.textTheme.headlineSmall,
                ),
                const Text('Real-time updates via Firebase Realtime Database'),
                if (widget.isEmulatorMode) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.developer_board, size: 18),
                        label: const Text('Local RTDB Emulator Mode'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData &&
                    !snapshot.hasError)
                  _buildLoadingState()
                else if (snapshot.hasError)
                  _buildErrorState(theme, colors, snapshot.error!)
                else if ((snapshot.data ?? const <Announcement>[]).isEmpty)
                  _buildEmptyState(theme, colors)
                else
                  ...snapshot.data!.map(
                    (announcement) => AnnouncementCard(
                      key: ValueKey(announcement.id),
                      announcement: announcement,
                      onEdit: () => _openEditDialog(announcement),
                      onDelete: () => _confirmDelete(announcement),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() => const Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            CircularProgressIndicator(semanticsLabel: 'Loading announcements'),
            SizedBox(height: 16),
            Text('Loading announcements…'),
          ],
        ),
      );

  Widget _buildErrorState(ThemeData theme, ColorScheme colors, Object error) {
    final message = error is AnnouncementException
        ? error.message
        : 'Could not sync announcements. Check your connection and try again.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.cloud_off, size: 48, color: colors.error),
            const SizedBox(height: 12),
            Text(
              'Announcements unavailable',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _resubscribe,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colors) {
    return Card(
      elevation: 0,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 56,
              color: colors.onPrimaryContainer,
            ),
            const SizedBox(height: 12),
            Text(
              'No announcements yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Publish an announcement below or add one in Firebase Console to see it appear live.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _openCreateDialog,
              icon: const Icon(Icons.add),
              label: const Text('Publish Announcement'),
            ),
          ],
        ),
      ),
    );
  }
}
