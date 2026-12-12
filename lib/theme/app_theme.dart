import 'package:flutter/material.dart';
import 'app_palette.dart';

class AppTheme {
  static const Color primaryColor = AppPalette.crimson;
  static const Color secondaryColor = AppPalette.sunny;
  static const Color accentColor = AppPalette.coral;
  static const Color dangerColor = AppPalette.seismoRed;
  static const Color successColor = AppPalette.mintDeep;
  static const Color warningColor = AppPalette.sunnyDeep;

  static const Color backgroundColor = AppPalette.cream;
  static const Color surfaceColor = AppPalette.cardBg;
  static const Color textPrimary = AppPalette.navy;
  static const Color textSecondary = AppPalette.inkSoft;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppPalette.cream,
      primaryColor: AppPalette.crimson,
      colorScheme: const ColorScheme.light(
        primary: AppPalette.crimson,
        secondary: AppPalette.sunny,
        error: AppPalette.seismoRed,
        surface: AppPalette.cardBg,
        onPrimary: Colors.white,
        onSecondary: AppPalette.navy,
        onSurface: AppPalette.navy,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.quakeBgTop,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Anton',
          fontSize: 20,
          letterSpacing: 1.0,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppPalette.cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppPalette.lineBorder, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppPalette.crimson,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
