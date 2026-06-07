import 'package:flutter/material.dart';

/// "Deep Earth" palette — charcoal base with neon cyan / electric green accents.
abstract final class AppColors {
  static const Color charcoal = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceElevated = Color(0xFF2A2A2A);

  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color electricGreen = Color(0xFF39FF14);
  static const Color mutedText = Color(0xFF9E9E9E);
  static const Color errorRed = Color(0xFFFF5252);
}

/// Single dark theme used across the courier agent UI.
abstract final class AppTheme {
  static ThemeData get deepEarth {
    const cyan = AppColors.neonCyan;
    const green = AppColors.electricGreen;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.charcoal,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: cyan,
        secondary: green,
        onPrimary: AppColors.charcoal,
        onSecondary: AppColors.charcoal,
        onSurface: Colors.white,
        error: AppColors.errorRed,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        bodyMedium: TextStyle(color: AppColors.mutedText, height: 1.4),
        labelLarge: TextStyle(
          color: cyan,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.2,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: cyan,
        linearTrackColor: AppColors.surfaceElevated,
        circularTrackColor: AppColors.surfaceElevated,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: const TextStyle(color: AppColors.mutedText),
        hintStyle: TextStyle(color: AppColors.mutedText.withValues(alpha: 0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceElevated),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceElevated),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cyan, width: 1.5),
        ),
      ),
    );
  }
}
