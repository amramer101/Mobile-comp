import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';

/// Named routes. Agreed structure:
///   /login -> LoginScreen (outside the bottom bar)
///   /home  -> MainShell   (bottom bar with the 5 main tabs)
///
/// Member 1 (Auth): to keep the user signed in after restart, replace the
/// initialRoute in app.dart with an AuthGate that listens to
/// FirebaseAuth.instance.authStateChanges() and returns MainShell or LoginScreen.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String home = '/home';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _page(const MainShell(), settings);
      case login:
      default:
        return _page(const LoginScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings s) {
    return MaterialPageRoute<dynamic>(builder: (_) => child, settings: s);
  }
}
