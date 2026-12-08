import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart';
import 'settings/settings_service.dart';
import 'theme/app_theme.dart';

double? debugForceTextScale;

class SmartCampusApp extends StatelessWidget {
  final String? firebaseInitError;

  const SmartCampusApp({
    super.key,
    this.firebaseInitError,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Smart Campus',
          debugShowCheckedModeBanner: false,

          themeMode: mode,
          theme: AppTheme.light,

          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppTheme.light.colorScheme.primary,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),

          home: firebaseInitError != null
              ? FirebaseErrorScreen(error: firebaseInitError!)
              : const AuthGate(),

          builder: (context, child) {
            final media = MediaQuery.of(context);
            final forced = debugForceTextScale;

            final TextScaler scaler = forced != null
                ? TextScaler.linear(forced)
                : media.textScaler.clamp(
                    minScaleFactor: 1.0,
                    maxScaleFactor: 2.0,
                  );

            return MediaQuery(
              data: media.copyWith(textScaler: scaler),
              child: child!,
            );
          },
        );
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthServiceBase _authService;
  late final ProfileServiceBase _profileService;

  @override
  void initState() {
    super.initState();

    _profileService = const FirestoreProfileService();

    _authService = FirebaseAuthService(
      profileService: _profileService,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Unable to check authentication status.'),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return LoginScreen(
            authService: _authService,
          );
        }

        return MainShell(
          uid: user.uid,
          userEmail: user.email ?? '',
          authService: _authService,
          profileService: _profileService,
        );
      },
    );
  }
}

class FirebaseErrorScreen extends StatelessWidget {
  final String error;

  const FirebaseErrorScreen({
    super.key,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Setup Required'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Firebase could not be initialized.\n\n$error',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
