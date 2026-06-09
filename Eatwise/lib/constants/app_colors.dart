import 'package:flutter/material.dart';

/// Single source of truth for all app colors.
/// All screens, widgets and services MUST use these constants instead of hardcoded values.
class AppColors {
  AppColors._();

  // ─── Brand ────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF80B851);
  static const Color primaryDark = Color(0xFF5A8F35);
  static const Color primaryLight = Color(0xFF9FCC72);

  // ─── Base ─────────────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // ─── Backgrounds ──────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color cardDark = Color(0xFF1A1A1A);

  // ─── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textDarkPrimary = Color(0xFFFFFFFF);
  static const Color textDarkSecondary = Color(0xFFBBBBBB);

  // ─── Borders ─────────────────────────────────────────────────────────────
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderDark = Color(0xFF404040);

  // ─── Status ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF80B851);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // ─── Dosha ───────────────────────────────────────────────────────────────
  static const Color vata = Color(0xFF6B7FD4);   // Blue-purple
  static const Color pitta = Color(0xFFE8704A);  // Orange-red
  static const Color kapha = Color(0xFF4CAF50);  // Green

  // ─── Snackbar ────────────────────────────────────────────────────────────
  static const Color snackSuccess = Color(0xFF80B851);
  static const Color snackError = Color(0xFFD32F2F);
  static const Color snackWarning = Color(0xFFFFA726);

  // ─── Score colors ────────────────────────────────────────────────────────
  static Color scoreColor(int score) {
    if (score >= 85) return primary;
    if (score >= 70) return primaryLight;
    if (score >= 50) return warning;
    if (score >= 30) return Color(0xFFFF7043);
    return error;
  }

  // ─── Theme helpers ───────────────────────────────────────────────────────
  static Color bg(bool isDark) => isDark ? backgroundDark : backgroundLight;
  static Color surface(bool isDark) => isDark ? surfaceDark : surfaceLight;
  static Color card(bool isDark) => isDark ? cardDark : surfaceLight;
  static Color text(bool isDark) => isDark ? textDarkPrimary : textPrimary;
  static Color subText(bool isDark) => isDark ? textDarkSecondary : textSecondary;
  static Color borderColor(bool isDark) => isDark ? borderDark : border;
  static Color inputFill(bool isDark) => isDark ? cardDark : surfaceLight;
  static Color appBar(bool isDark) => isDark ? backgroundDark : surfaceLight;
}
