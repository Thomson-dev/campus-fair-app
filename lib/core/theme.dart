import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

abstract class AppTheme {
  // ─── Dark ────────────────────────────────────────────────────────────────────

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.orange,
        secondary: AppColors.teal,
        tertiary: AppColors.purple,
        surface: AppColors.darkSurface,
        error: AppColors.red,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.darkTextPrimary,
      ),
      textTheme: _textTheme(base.textTheme, AppColors.darkTextPrimary, AppColors.darkTextSecondary, AppColors.darkTextMuted),
      appBarTheme: _appBar(AppColors.darkBackground, AppColors.darkTextPrimary),
      inputDecorationTheme: _input(AppColors.darkSurfaceAlt, AppColors.darkBorder, AppColors.darkTextMuted),
      dividerTheme: const DividerThemeData(color: AppColors.darkBorder, thickness: 1, space: 0),
      bottomNavigationBarTheme: _navBar(AppColors.darkSurface, AppColors.darkTextMuted),
      cardTheme: _card(AppColors.darkSurface, AppColors.darkBorder),
    );
  }

  // ─── Light ───────────────────────────────────────────────────────────────────

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.orange,
        secondary: AppColors.teal,
        tertiary: AppColors.purple,
        surface: AppColors.lightSurface,
        error: AppColors.red,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.lightTextPrimary,
      ),
      textTheme: _textTheme(base.textTheme, AppColors.lightTextPrimary, AppColors.lightTextSecondary, AppColors.lightTextMuted),
      appBarTheme: _appBar(AppColors.lightBackground, AppColors.lightTextPrimary),
      inputDecorationTheme: _input(AppColors.lightSurfaceAlt, AppColors.lightBorder, AppColors.lightTextMuted),
      dividerTheme: const DividerThemeData(color: AppColors.lightBorder, thickness: 1, space: 0),
      bottomNavigationBarTheme: _navBar(AppColors.lightSurface, AppColors.lightTextMuted),
      cardTheme: _card(AppColors.lightSurface, AppColors.lightBorder),
    );
  }

  // ─── Shared builders ─────────────────────────────────────────────────────────

  static TextTheme _textTheme(TextTheme base, Color tp, Color ts, Color tm) =>
      GoogleFonts.poppinsTextTheme(base).copyWith(
        displayLarge:  GoogleFonts.plusJakartaSans(fontSize: 36, fontWeight: FontWeight.w600, color: tp, letterSpacing: -0.5),
        displayMedium: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w600, color: tp, letterSpacing: -0.4),
        displaySmall:  GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w500, color: tp, letterSpacing: -0.3),
        headlineMedium:GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w500, color: tp),
        headlineSmall: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w500, color: tp),
        titleLarge:    GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: tp),
        titleMedium:   GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w500, color: tp),
        titleSmall:    GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: tp),
        bodyLarge:     GoogleFonts.plusJakartaSans(fontSize: 14, color: ts, height: 1.7),
        bodyMedium:    GoogleFonts.plusJakartaSans(fontSize: 12, color: ts, height: 1.7),
        bodySmall:     GoogleFonts.plusJakartaSans(fontSize: 11, color: tm, height: 1.6),
        labelLarge:    GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: tp),
        labelMedium:   GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: ts, letterSpacing: 0.3),
        labelSmall:    GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: tm, letterSpacing: 1.2),
      );

  static AppBarTheme _appBar(Color bg, Color fg) => AppBarTheme(
    backgroundColor: bg,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w500, color: fg),
    iconTheme: IconThemeData(color: fg, size: 22),
  );

  static InputDecorationTheme _input(Color fill, Color border, Color hint) => InputDecorationTheme(
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.orange, width: 1.5)),
    errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.red)),
    hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: hint),
  );

  static BottomNavigationBarThemeData _navBar(Color bg, Color unselected) => BottomNavigationBarThemeData(
    backgroundColor: bg,
    selectedItemColor: AppColors.orange,
    unselectedItemColor: unselected,
    type: BottomNavigationBarType.fixed,
    elevation: 0,
    selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
    unselectedLabelStyle: const TextStyle(fontSize: 10),
  );

  static CardThemeData _card(Color bg, Color border) => CardThemeData(
    color: bg,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: border)),
    margin: EdgeInsets.zero,
  );
}
