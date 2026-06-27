import 'package:flutter/material.dart';
import 'package:get/get.dart';

// ─── Raw palette — Dark mode (unchanged) ────────────────────────────────────

const _dBackground    = Color(0xFF09090E);
const _dSurface       = Color(0xFF0F0F18);
const _dSurfaceAlt    = Color(0xFF141420);
const _dSurfaceHigh   = Color(0xFF1A1A28);
const _dBorder        = Color(0xFF1A1A26);
const _dBorderLight   = Color(0xFF22222E);
const _dTextPrimary   = Color(0xFFE2DDD5);
const _dTextSecondary = Color(0xFF8B8B9E);
const _dTextMuted     = Color(0xFF444455);

// ─── Raw palette — light mode ───────────────────────────────────────────────
// Indigo primary · orange accent · green success · slate background.

const _lBackground    = Color(0xFFF8FAFC); // slate-50
const _lSurface       = Color(0xFFFFFFFF); // white cards
const _lSurfaceAlt    = Color(0xFFF1F5F9); // slate-100 — inputs, tags
const _lSurfaceHigh   = Color(0xFFE2E8F0); // slate-200 — pressed/elevated
const _lBorder        = Color(0xFFE2E8F0); // slate-200 dividers
const _lBorderLight   = Color(0xFFF1F5F9); // slate-100 border
const _lTextPrimary   = Color(0xFF0F172A); // slate-900
const _lTextSecondary = Color(0xFF475569); // slate-600
const _lTextMuted     = Color(0xFF94A3B8); // slate-400 — captions, hints

// ─── AppColors ────────────────────────────────────────────────────────────────

abstract class AppColors {
  // Brand palette — Indigo + Orange
  static const orange      = Color(0xFF4F46E5); // indigo — primary CTA / interactive
  static const orangeLight = Color(0xFF6366F1); // lighter indigo
  static const teal        = Color(0xFF22C55E); // green — success / positive states
  static const purple      = Color(0xFF7C3AED); // violet — tertiary accent
  static const red         = Color(0xFFEF4444); // semantic — errors / disputes
  static const amber       = Color(0xFFF97316); // orange accent — secondary CTA / warnings
  static const success     = Color(0xFF22C55E); // alias for teal
  static const white       = Color(0xFFFFFFFF);
  static const black       = Color(0xFF000000);

  // Const raw values exposed for ThemeData construction
  static const darkBackground     = _dBackground;
  static const darkSurface        = _dSurface;
  static const darkSurfaceAlt     = _dSurfaceAlt;
  static const darkBorder         = _dBorder;
  static const darkTextPrimary    = _dTextPrimary;
  static const darkTextSecondary  = _dTextSecondary;
  static const darkTextMuted      = _dTextMuted;

  static const lightBackground    = _lBackground;
  static const lightSurface       = _lSurface;
  static const lightSurfaceAlt    = _lSurfaceAlt;
  static const lightBorder        = _lBorder;
  static const lightTextPrimary   = _lTextPrimary;
  static const lightTextSecondary = _lTextSecondary;
  static const lightTextMuted     = _lTextMuted;

  // Adaptive getters — use in widget build() methods
  static Color get background    => Get.isDarkMode ? _dBackground    : _lBackground;
  static Color get surface       => Get.isDarkMode ? _dSurface       : _lSurface;
  static Color get surfaceAlt    => Get.isDarkMode ? _dSurfaceAlt    : _lSurfaceAlt;
  static Color get surfaceHigh   => Get.isDarkMode ? _dSurfaceHigh   : _lSurfaceHigh;
  static Color get border        => Get.isDarkMode ? _dBorder        : _lBorder;
  static Color get borderLight   => Get.isDarkMode ? _dBorderLight   : _lBorderLight;
  static Color get textPrimary   => Get.isDarkMode ? _dTextPrimary   : _lTextPrimary;
  static Color get textSecondary => Get.isDarkMode ? _dTextSecondary : _lTextSecondary;
  static Color get textMuted     => Get.isDarkMode ? _dTextMuted     : _lTextMuted;

  static const List<Color> vendorColors = [
    Color(0xFF4F46E5), // indigo
    Color(0xFFF97316), // orange
    Color(0xFF22C55E), // green
    Color(0xFF6366F1), // light indigo
    Color(0xFF8B5CF6), // purple
  ];
}
