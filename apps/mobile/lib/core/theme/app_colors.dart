import 'package:flutter/material.dart';

abstract final class AppColors {
  // Light mode surfaces
  static const Color surfaceBackground = Color(0xFFF2F4F7);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFE8EBF0);

  // Dark mode surfaces
  static const Color darkBackground = Color(0xFF0F1117);
  static const Color darkCard = Color(0xFF1C2030);
  static const Color darkMuted = Color(0xFF2A3045);

  // Brand
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryVariant = Color(0xFF1D4ED8);

  // TOTP functional
  static const Color codeActive = Color(0xFF10B981);
  static const Color codeExpiring = Color(0xFFEF4444);
  static const Color ringTrack = Color(0xFFE2E8F0);
  static const Color ringTrackDark = Color(0xFF2A3045);

  // Text – light
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  // Text – dark
  static const Color textOnDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Status
  static const Color success = Color(0xFF059669);
  static const Color error = Color(0xFFDC2626);
  static const Color warning = Color(0xFFD97706);
}
