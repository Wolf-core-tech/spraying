import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors matching the screenshots
  static const Color primaryGreen = Color(0xFF1E7E34); // Deep forest agriculture green
  static const Color primaryDark = Color(0xFF14532D);
  static const Color primaryLight = Color(0xFF2E9B48);
  static const Color accentGreen = Color(0xFF34D399);

  // Backgrounds & Surface
  static const Color background = Color(0xFFF7FAF7);
  static const Color cardBg = Colors.white;
  static const Color surfaceMuted = Color(0xFFF1F5F9);

  // Status Colors
  static const Color statusPaidBg = Color(0xFFDCFCE7);
  static const Color statusPaidText = Color(0xFF15803D);
  static const Color statusPendingBg = Color(0xFFFEF3C7);
  static const Color statusPendingText = Color(0xFFB45309);
  static const Color statusActiveBg = Color(0xFFE0F2FE);
  static const Color statusActiveText = Color(0xFF0369A1);

  // Text Colors
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textLight = Colors.white;

  // Borders & Dividers
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderGreen = Color(0xFF86EFAC);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        secondary: accentGreen,
        background: background,
        surface: cardBg,
      ),
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      cardTheme: widget(
        child: CardTheme(
          color: cardBg,
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: borderLight, width: 1),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryGreen, width: 1.8),
        ),
      ),
    );
  }

  static CardThemeData? widget({required CardTheme child}) {}
}
