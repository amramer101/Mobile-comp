import 'package:flutter/material.dart';
import 'screens/campus_info_screen.dart';

void main() => runApp(const CampusWeatherApp());

class CampusWeatherApp extends StatelessWidget {
  const CampusWeatherApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Smart Campus',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF145A73)),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFF145A73)),
    home: const CampusInfoScreen(),
  );
}
