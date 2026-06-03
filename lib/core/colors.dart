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

// ─── Raw palette — Lagos Sun (light mode) ───────────────────────────────────
// Warm white base, bold orange, deep brown. Feels like a trade fair in daylight.

const _lBackground    = Color(0xFFFDFAF5); // warm white
const _lSurface       = Color(0xFFF5EFE4); // warm cream cards
const _lSurfaceAlt    = Color(0xFFEDE3D1); // inputs, tags, alt surfaces
const _lSurfaceHigh   = Color(0xFFE4D8C4); // pressed/elevated surfaces
const _lBorder        = Color(0xFFE2D5C4); // warm visible dividers
const _lBorderLight   = Color(0xFFEAE0D2); // lighter borders
const _lTextPrimary   = Color(0xFF2D1F0E); // deep brown — body + headings
const _lTextSecondary = Color(0xFF6B5A48); // mid brown — secondary text
const _lTextMuted     = Color(0xFF9E8E7A); // warm gray — captions, hints

// ─── AppColors ────────────────────────────────────────────────────────────────

abstract class AppColors {
  // Brand — Lagos Sun primary palette
  static const orange      = Color(0xFFE8561A); // bold orange (primary CTA)
  static const orangeLight = Color(0xFFFF7035);
  static const teal        = Color(0xFF0F9E7B); // kept as interactive accent
  static const purple      = Color(0xFF6B4FD8);
  static const red         = Color(0xFFD94040);
  static const amber       = Color(0xFFC98A10);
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

  static const List<List<Color>> vendorGradients = [
    [Color(0xFFE8561A), Color(0xFFD94040)], // orange-red  (Zara Eats)
    [Color(0xFF6B4FD8), Color(0xFF3B2FA0)], // purple      (Lagos Fashion)
    [Color(0xFF0F9E7B), Color(0xFF0A7A5E)], // teal        (TechHub)
    [Color(0xFFD94088), Color(0xFF9B2FAA)], // pink-purple (Wellness by Ada)
    [Color(0xFFC98A10), Color(0xFFE8561A)], // amber-orange(ArtCraft)
  ];
}
