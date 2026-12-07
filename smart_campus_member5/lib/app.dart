import 'package:flutter/material.dart';
import 'navigation/app_routes.dart';
import 'theme/app_theme.dart';

double? debugForceTextScale;

class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Campus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRoutes.onGenerateRoute,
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
  }
}
