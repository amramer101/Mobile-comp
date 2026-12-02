import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase configuration for the Smart Campus Announcements module.
///
/// Configured for the `mobile-computing-d8e28` Firebase project (Web & Android)
/// using the `europe-west1` Realtime Database instance.
///
/// When running locally against the Firebase Realtime Database Emulator
/// (`--dart-define=USE_FIREBASE_EMULATOR=true`), demo emulator options are used
/// automatically.
class DefaultFirebaseOptions {
  static const bool useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
  static const String emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );
  static const int emulatorPort = int.fromEnvironment(
    'FIREBASE_DATABASE_EMULATOR_PORT',
    defaultValue: 9000,
  );

  static const String databaseUrl =
      'https://mobile-computing-d8e28-default-rtdb.europe-west1.firebasedatabase.app';

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyArU0ozh1pU3rilfLMmuqmdr0loo1iuHss',
    appId: '1:652659139900:web:d37a0a76004d2691ed6a39',
    messagingSenderId: '652659139900',
    projectId: 'mobile-computing-d8e28',
    authDomain: 'mobile-computing-d8e28.firebaseapp.com',
    databaseURL: databaseUrl,
    storageBucket: 'mobile-computing-d8e28.firebasestorage.app',
    measurementId: 'G-WZ53EEMB4M',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBM_qOyPSp7cF8SRpoWcHkoX3EK0om09ao',
    appId: '1:652659139900:android:9eb50319caba0bb9ed6a39',
    messagingSenderId: '652659139900',
    projectId: 'mobile-computing-d8e28',
    databaseURL: databaseUrl,
    storageBucket: 'mobile-computing-d8e28.firebasestorage.app',
  );

  static FirebaseOptions get emulator => FirebaseOptions(
        apiKey: 'demo-api-key',
        appId: '1:1234567890:web:smartcampusmember2',
        messagingSenderId: '1234567890',
        projectId: 'demo-smart-campus',
        authDomain: 'demo-smart-campus.firebaseapp.com',
        databaseURL:
            'http://$emulatorHost:$emulatorPort/?ns=demo-smart-campus-default-rtdb',
        storageBucket: 'demo-smart-campus.appspot.com',
      );

  static bool get isConfigured {
    if (useEmulator) return true;
    final options = currentPlatform;
    return options.apiKey.isNotEmpty &&
        options.appId.isNotEmpty &&
        options.projectId.isNotEmpty &&
        (options.databaseURL ?? '').isNotEmpty;
  }

  static FirebaseOptions get currentPlatform {
    if (useEmulator) {
      return emulator;
    }
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for '
          '${defaultTargetPlatform.name}. Run `flutterfire configure` to '
          'enable this platform.',
        );
    }
  }
}
