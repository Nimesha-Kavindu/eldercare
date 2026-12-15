import 'package:flutter/material.dart';

/// High-contrast, accessibility-first theme designed for elderly users (60–85+)
/// with low vision and limited tech literacy.
class AppTheme {
  AppTheme._();

  // Core High-Contrast Palette
  static const Color backgroundCream = Color(0xFFFAF9F6);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color textCharcoal = Color(0xFF1A1A1A);
  static const Color textMuted = Color(0xFF4B5563);

  // Action & Status Colors
  static const Color emeraldGreen = Color(0xFF1B7A43);
  static const Color emeraldLight = Color(0xFFE6F4EC);
  static const Color warmAmber = Color(0xFFD97706);
  static const Color amberLight = Color(0xFFFEF3C7);
  static const Color alertRed = Color(0xFFB91C1C);
  static const Color alertRedLight = Color(0xFFFEE2E2);
  static const Color calmBlue = Color(0xFF1D4ED8);
  static const Color calmBlueLight = Color(0xFFDBEAFE);
  static const Color borderGrey = Color(0xFFD1D5DB);

  static ThemeData get seniorTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: emeraldGreen,
      onPrimary: Colors.white,
      secondary: warmAmber,
      onSecondary: Colors.white,
      error: alertRed,
      onError: Colors.white,
      surface: surfaceWhite,
      onSurface: textCharcoal,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundCream,
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundCream,
        foregroundColor: textCharcoal,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textCharcoal,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: textCharcoal,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textCharcoal,
          height: 1.3,
        ),
        titleLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textCharcoal,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textCharcoal,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: textCharcoal,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: textCharcoal,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 64),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: textCharcoal, width: 2),
          foregroundColor: textCharcoal,
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        labelStyle: const TextStyle(fontSize: 20, color: textCharcoal, fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(fontSize: 20, color: textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderGrey, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderGrey, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: emeraldGreen, width: 2.5),
        ),
      ),
    );
  }
}
