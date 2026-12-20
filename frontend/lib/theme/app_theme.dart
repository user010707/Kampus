import 'package:material_ui/material_ui.dart';

/// Colors from the Campusly design. Use these instead of typing hex values.
abstract final class AppColors {
  static const primary = Color(0xFF6558E8);
  static const primaryDark = Color(0xFF5144D6);
  static const primaryTint = Color(0xFFEEEAFE);
  static const barTint = Color(0xFFDDD8FC);
  static const background = Color(0xFFF8F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const text = Color(0xFF202238);
  static const textMuted = Color(0xFF686E82);
  static const iconMuted = Color(0xFF85899B);
  static const border = Color(0xFFE9EAF1);
  static const success = Color(0xFF137B58);
  static const successTint = Color(0xFFE8F7F1);
  static const danger = Color(0xFFA93340);
  static const dangerIcon = Color(0xFFE45B67);
  static const dangerTint = Color(0xFFFFF0F1);
}

/// Inter everywhere, the light grey page background, no shadows and no ripples.
final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'Inter',
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.surface,
  ),
  splashFactory: NoSplash.splashFactory,
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  hoverColor: Colors.transparent,
  shadowColor: Colors.transparent,
  cardTheme: const CardThemeData(
    elevation: 0,
    color: AppColors.surface,
    shadowColor: Colors.transparent,
  ),
  appBarTheme: const AppBarTheme(elevation: 0, scrolledUnderElevation: 0),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: AppColors.primary,
  ),
);
