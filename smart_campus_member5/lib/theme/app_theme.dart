import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Nunito';

  static ThemeData get light => _build(_lightScheme, AppColors.lightBackground);

  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: AppColors.indigo,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.indigo,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE0E1FF),
    onPrimaryContainer: const Color(0xFF1A1B5E),
    secondary: AppColors.teal,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFD3F2EE),
    onSecondaryContainer: const Color(0xFF053D3A),
    tertiary: AppColors.coral,
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFFFE3D6),
    onTertiaryContainer: const Color(0xFF5C1D05),
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightText,
    onSurfaceVariant: AppColors.lightTextMuted,
    outline: const Color(0xFF7A80A3),
    outlineVariant: const Color(0xFFD9DCEB),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFF6F7FB),
    surfaceContainer: const Color(0xFFF0F2F9),
    surfaceContainerHigh: const Color(0xFFEBEDF7),
    surfaceContainerHighest: const Color(0xFFE5E8F4),
  );

  // Theme builder
  static ThemeData _build(ColorScheme cs, Color scaffoldBackground) {
    final baseText = ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      fontFamily: fontFamily,
    ).textTheme.apply(bodyColor: cs.onSurface, displayColor: cs.onSurface);

    final text = baseText.copyWith(
      headlineMedium: baseText.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
      headlineSmall: baseText.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w800, height: 1.25),
      titleLarge: baseText.titleLarge
          ?.copyWith(fontWeight: FontWeight.w800, height: 1.3),
      titleMedium: baseText.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
      titleSmall: baseText.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
      bodyLarge: baseText.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: baseText.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
      bodySmall: baseText.bodySmall?.copyWith(fontSize: 13, height: 1.45),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      labelMedium: baseText.labelMedium?.copyWith(fontWeight: FontWeight.w600),
    );

    final roundedShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const minButtonSize = Size(48, 52); 

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: cs.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: cs.primaryContainer,
        elevation: 3,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? cs.onSurface : cs.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 26,
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          shape: roundedShape,
          textStyle: text.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: minButtonSize,
          shape: roundedShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          shape: roundedShape,
          side: BorderSide(color: cs.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: roundedShape,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.tertiary,
        foregroundColor: cs.onTertiary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }
}
