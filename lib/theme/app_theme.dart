import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
    static const Color primary = Color(0xFFFF6B35);
    static const Color secondary = Color(0xFF4ECDC4);
    static const Color background = Color(0xFFF5F5F0);
    static const Color textPrimary = Color(0xFF1A1A2E);
    static const Color textSecondary = Color(0xFF888888);
    static const Color starColor = Color(0xFFFF6B35);
    static const Color success = Color(0xFF4CAF50);
    static const Color white = Colors.white;

    static ThemeData get lightTheme {
        return ThemeData(
            primaryColor: primary,
            scaffoldBackgroundColor: background,
            colorScheme: ColorScheme.fromSeed(
                seedColor: primary,
        primary: primary,
        secondary: secondary,
        background: background,
        ),
        textTheme: GoogleFonts.nunitoTextTheme(),
        appBarTheme: AppBarTheme(
        backgroundColor: white,
        foregroundColor: textPrimary,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
        color: textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        ),
        ),
        ),
        inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
        ),
        enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEEEEEE)),
        ),
        focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: CardThemeData(
        color: white,
        elevation: 2,
        shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        ),
        ),
        );
    }
}