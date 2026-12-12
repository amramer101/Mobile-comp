import 'package:flutter/material.dart';
import 'features/schedule/data/schedule_repository.dart';
import 'features/schedule/screens/schedule_screen.dart';
import 'features/settings/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScheduleRepository.init(); // Hive
  await SettingsService.load(); // SharedPreferences
  runApp(const MemberThreeApp());
}

class MemberThreeApp extends StatelessWidget {
  const MemberThreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.themeMode,
      builder: (_, mode, __) => MaterialApp(
        title: 'Smart Campus - Schedule',
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const ScheduleScreen(),
      ),
    );
  }
}
