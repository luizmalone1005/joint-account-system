import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================================
//  JOINTBANK APP THEME
//  Clean banking aesthetic: deep navy + gold accent
// ============================================================

class AppColors {
  static const navy950 = Color(0xFF060D1F);
  static const navy900 = Color(0xFF0B1629);
  static const navy800 = Color(0xFF101F3A);
  static const navy700 = Color(0xFF16274A);
  static const navy600 = Color(0xFF1E3460);
  static const navy400 = Color(0xFF3D5A8A);

  static const gold500 = Color(0xFFD4A843);
  static const gold400 = Color(0xFFE0BC6A);
  static const gold300 = Color(0xFFECD08E);

  static const green500 = Color(0xFF1AAB5F);
  static const green100 = Color(0xFFD1F5E4);
  static const red500   = Color(0xFFE53E3E);
  static const red100   = Color(0xFFFED7D7);
  static const amber500 = Color(0xFFD97706);
  static const amber100 = Color(0xFFFEF3C7);
  static const blue500  = Color(0xFF3B82F6);
  static const blue100  = Color(0xFFDBEAFE);
  static const purple500 = Color(0xFF7C3AED);
  static const purple100 = Color(0xFFEDE9FE);

  static const textPrimary   = Color(0xFFF0F4F8);
  static const textSecondary = Color(0xFF94A8BE);
  static const textMuted     = Color(0xFF5A7290);

  static const surface1 = Color(0xFF0F1D35);
  static const surface2 = Color(0xFF162540);
  static const surface3 = Color(0xFF1C2E4A);
  static const border   = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.navy950,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold500,
      surface: AppColors.surface2,
      onSurface: AppColors.textPrimary,
    ),
    textTheme: GoogleFonts.soraTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.navy900,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.sora(
        fontSize: 18, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface3,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.gold500, width: 1.5),
      ),
      labelStyle: GoogleFonts.sora(color: AppColors.textMuted, fontSize: 13),
      hintStyle: GoogleFonts.sora(color: AppColors.textMuted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.gold500,
        foregroundColor: AppColors.navy950,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.sora(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    cardTheme: CardTheme(
      color: AppColors.surface2,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerColor: AppColors.border,
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.navy900,
      selectedItemColor: AppColors.gold500,
      unselectedItemColor: AppColors.textMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
  );
}

// API base URL
const String kBaseUrl = 'http://10.0.2.2:8080/api'; // Android emulator
// const String kBaseUrl = 'http://localhost:8080/api'; // iOS simulator
