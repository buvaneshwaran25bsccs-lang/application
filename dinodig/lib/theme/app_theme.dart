import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFFF8EC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sandyAmber = Color(0xFFF5A623);
  static const Color deepAmber = Color(0xFFD97706);
  static const Color dinoGreen = Color(0xFF2E9E6B);
  static const Color leafGreen = Color(0xFF63C795);
  static const Color skyTeal = Color(0xFF29A9C4);
  static const Color terracotta = Color(0xFFE0644B);
  static const Color berryPurple = Color(0xFF7B5AC9);
  static const Color ink = Color(0xFF2E2A25);
  static const Color mutedInk = Color(0xFF6E655B);
  static const Color dirtDark = Color(0xFF7A4B2A);
  static const Color dirtMid = Color(0xFFA06A3E);
  static const Color rockSlate = Color(0xFF6E7681);
  static const Color sandLight = Color(0xFFE8C587);
  static const Color boneCream = Color(0xFFF6EED9);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.dinoGreen,
        primary: AppColors.dinoGreen,
        secondary: AppColors.sandyAmber,
        tertiary: AppColors.skyTeal,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
          letterSpacing: 0.3,
        ),
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
        titleLarge: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        titleMedium: const TextStyle(
          fontSize: 17.5,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        bodyLarge: const TextStyle(
          fontSize: 16.5,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14.5,
          color: AppColors.mutedInk,
          height: 1.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 3,
        shadowColor: AppColors.ink.withValues(alpha: 0.09),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dinoGreen,
          foregroundColor: Colors.white,
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          textStyle: const TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
