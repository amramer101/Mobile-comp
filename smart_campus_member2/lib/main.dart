import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/announcements_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? initError;
  if (!DefaultFirebaseOptions.isConfigured) {
    initError =
        'Firebase is not configured yet. Update lib/firebase_options.dart '
        '(or run with --dart-define=USE_FIREBASE_EMULATOR=true for the local '
        'Firebase Realtime Database Emulator).';
  } else {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      if (DefaultFirebaseOptions.useEmulator) {
        FirebaseDatabase.instance.useDatabaseEmulator(
          DefaultFirebaseOptions.emulatorHost,
          DefaultFirebaseOptions.emulatorPort,
        );
      }
    } catch (error) {
      initError = 'Failed to initialize Firebase: $error';
    }
  }

  runApp(CampusAnnouncementsApp(initError: initError));
}

class CampusAnnouncementsApp extends StatelessWidget {
  final String? initError;

  const CampusAnnouncementsApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Campus',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF145A73),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF145A73),
      ),
      home: initError != null
          ? _FirebaseConfigErrorScreen(message: initError!)
          : const AnnouncementsScreen(
              isEmulatorMode: DefaultFirebaseOptions.useEmulator,
            ),
    );
  }
}

class _FirebaseConfigErrorScreen extends StatelessWidget {
  final String message;

  const _FirebaseConfigErrorScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.settings_outlined, size: 48, color: colors.error),
                    const SizedBox(height: 12),
                    Text(
                      'Firebase Setup Required',
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(message, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
