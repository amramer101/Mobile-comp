import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? firebaseError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    firebaseError = e.toString();
  }

  runApp(
    SmartCampusAuthApp(
      firebaseInitError: firebaseError,
    ),
  );
}

/// Root widget for Member 1 (Firebase Auth & Firestore Profile), preserving
/// user session state via [AuthServiceBase.authStateChanges].
class SmartCampusAuthApp extends StatelessWidget {
  final AuthServiceBase? authService;
  final ProfileServiceBase? profileService;
  final String? firebaseInitError;

  const SmartCampusAuthApp({
    super.key,
    this.authService,
    this.profileService,
    this.firebaseInitError,
  });

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1565C0);

    return MaterialApp(
      title: 'Smart Campus - Auth & Profile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (firebaseInitError != null) {
      return _FirebaseSetupRequiredScreen(error: firebaseInitError!);
    }

    final activeAuth = authService ?? FirebaseAuthService();
    final activeProfile = profileService ?? const FirestoreProfileService();

    return StreamBuilder<AuthUser?>(
      stream: activeAuth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(authService: activeAuth);
        }

        return ProfileScreen(
          uid: user.uid,
          fallbackEmail: user.email,
          authService: activeAuth,
          profileService: activeProfile,
        );
      },
    );
  }
}

class _FirebaseSetupRequiredScreen extends StatelessWidget {
  final String error;

  const _FirebaseSetupRequiredScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase Setup Required')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.cloud_off, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Firebase is not configured yet',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Run `flutterfire configure` to connect your Firebase project.\n\nDetails: $error',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
