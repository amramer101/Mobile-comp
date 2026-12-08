import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'data/schedule_repository.dart';
import 'settings/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? firebaseError;

  // 1. Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Configure Firebase Emulator 
    if (DefaultFirebaseOptions.useEmulator) {
      FirebaseDatabase.instance.useDatabaseEmulator(
        DefaultFirebaseOptions.emulatorHost,
        DefaultFirebaseOptions.emulatorPort,
      );
    }
  } catch (error) {
    firebaseError = error.toString();
    debugPrint('Firebase initialization failed: $error');
  }

  // 2. Initialize Hive for Schedule
  await ScheduleRepository.init();

  // 3. Load saved Settings
  await SettingsService.load();

  // 4. Run application
  runApp(
    SmartCampusApp(
      firebaseInitError: firebaseError,
    ),
  );
}
