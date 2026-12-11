import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for the Smart Campus App (`mobile-55580`).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'run `flutterfire configure` to generate them.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform - '
          'run `flutterfire configure` to generate them.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBESBC7pmU4U0MMjkPYpMjyXW6DroGi_nA',
    appId: '1:338580195756:android:8370f831c28d129a38d209',
    messagingSenderId: '338580195756',
    projectId: 'mobile-55580',
    databaseURL: 'https://mobile-55580-default-rtdb.firebaseio.com',
    storageBucket: 'mobile-55580.firebasestorage.app',
  );
}
