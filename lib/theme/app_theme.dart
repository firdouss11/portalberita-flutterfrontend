import 'package:flutter/material.dart';

class AppTheme {
  static const MaterialColor primaryBlue =
      MaterialColor(0xFF0B63FF, <int, Color>{
        50: Color(0xFFE6F0FF),
        100: Color(0xFFBFD9FF),
        200: Color(0xFF99C1FF),
        300: Color(0xFF73A9FF),
        400: Color(0xFF4D92FF),
        500: Color(0xFF266BFF),
        600: Color(0xFF0B63FF),
        700: Color(0xFF0958E6),
        800: Color(0xFF084EC0),
        900: Color(0xFF063B99),
      });

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      primarySwatch: primaryBlue,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue.shade600,
        secondary: primaryBlue.shade200,
      ),
      appBarTheme: const AppBarTheme(
        foregroundColor: Colors.white,
        backgroundColor: Color(0xFF0B63FF),
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue.shade600,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
