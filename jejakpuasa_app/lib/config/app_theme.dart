import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ============================
  // Palet Warna JejakPuasa
  // ============================
  static const Color primaryGreen = Color(0xFF8EAF9D);   // Calming Green
  static const Color accentGold   = Color(0xFFEEDC82);   // Soft Gold
  static const Color background   = Color(0xFFF9F9F9);   // Broken White
  static const Color textDark     = Color(0xFF2C3E50);   // Dark Charcoal
  static const Color errorRed     = Color(0xFFE74C3C);   // Status broken
  static const Color greyLight    = Color(0xFFBDC3C7);   // Status planned

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary:   primaryGreen,
        onPrimary: Colors.white,
        secondary: accentGold,
        onSecondary: textDark,
        error: errorRed,
        onError: Colors.white,
        surface: background,
        onSurface: textDark,
      ),
      scaffoldBackgroundColor: background,
      // Tipografi menggunakan Google Fonts Inter
      textTheme: GoogleFonts.interTextTheme().copyWith(
        bodyMedium: GoogleFonts.inter(color: textDark),
        bodyLarge: GoogleFonts.inter(color: textDark, fontWeight: FontWeight.w500),
        titleLarge: GoogleFonts.inter(color: textDark, fontWeight: FontWeight.w700, fontSize: 20),
        titleMedium: GoogleFonts.inter(color: textDark, fontWeight: FontWeight.w600),
        labelMedium: GoogleFonts.inter(color: textDark),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        labelStyle: GoogleFonts.inter(color: Colors.grey.shade600),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryGreen,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primaryGreen,
        unselectedItemColor: greyLight,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }
}
