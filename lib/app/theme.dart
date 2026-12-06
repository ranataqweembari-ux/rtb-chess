import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RtbTheme {
  static const Color deepNavy = Color(0xFF0A1128);
  static const Color matteBlack = Color(0xFF12141D);
  static const Color cardSurface = Color(0xFF181C2B);
  static const Color metallicGold = Color(0xFFD4AF37);
  static const Color lightGold = Color(0xFFF3E5AB);
  static const Color ivoryText = Color(0xFFF8F9FA);
  static const Color mutedText = Color(0xFFA0A8B8);
  static const Color checkRed = Color(0xFFD32F2F);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepNavy,
      primaryColor: metallicGold,
      colorScheme: const ColorScheme.dark(
        primary: metallicGold,
        secondary: lightGold,
        surface: cardSurface,
        onPrimary: matteBlack,
        onSurface: ivoryText,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cinzel(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: metallicGold,
          letterSpacing: 2.5,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: ivoryText,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ivoryText,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: mutedText,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: metallicGold,
          foregroundColor: matteBlack,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.cinzel(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
