import 'package:flutter/material.dart';

/// App name, colours and Material theme based on Osmow's branding
/// (bold red, charcoal and a warm cream background).
class AppTheme {
  AppTheme._();

  static const String appName = "Osmow's Order Planner";

  static const Color osmowsRed = Color(0xFFD71920);
  static const Color charcoal = Color(0xFF1E1E1E);
  static const Color cream = Color(0xFFFFF7EE);
  static const Color white = Color(0xFFFFFFFF);
  static const Color overBudget = Color(0xFFB00020);

  /// Builds the light Material 3 theme used on every screen.
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: osmowsRed,
      primary: osmowsRed,
      onPrimary: white,
      secondary: charcoal,
      onSecondary: white,
      surface: cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: osmowsRed,
        foregroundColor: white,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: osmowsRed.withValues(alpha: 0.15),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: osmowsRed,
        foregroundColor: white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: osmowsRed,
          foregroundColor: white,
        ),
      ),
      cardTheme: const CardThemeData(
        color: white,
        elevation: 1,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: white,
      ),
    );
  }
}
