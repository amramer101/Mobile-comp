import 'package:flutter/material.dart';
import '../navigation/app_routes.dart';

/// PLACEHOLDER - Member 1 replaces the body with the real Firebase Auth UI(email, password, register/login, error messages)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cs.primary, cs.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.school_rounded,
                        size: 52, color: cs.onPrimary),
                  ),
                  const SizedBox(height: 24),
                  Text('Smart Campus',
                      style: text.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(
                    'Login screen - Member 1 (Firebase Auth) replaces this.',
                    style: text.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                        context, AppRoutes.home),
                    child: const Text('Continue (temporary)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
