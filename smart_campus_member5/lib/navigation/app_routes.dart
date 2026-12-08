import 'package:flutter/material.dart';
import '../screens/schedule_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String schedule = '/schedule';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case schedule:
        return MaterialPageRoute(
          builder: (_) => const ScheduleScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page not found'),
            ),
          ),
          settings: settings,
        );
    }
  }
}
