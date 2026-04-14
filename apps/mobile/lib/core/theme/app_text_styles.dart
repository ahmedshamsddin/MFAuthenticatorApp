import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  // Monospace font for TOTP code display
  static const String _monoFamily = 'RobotoMono';

  static const TextStyle totpCode = TextStyle(
    fontFamily: _monoFamily,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: 6.0,
  );

  static const TextStyle totpCodeSmall = TextStyle(
    fontFamily: _monoFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 4.0,
  );

  static const TextStyle issuerLabel = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle accountLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle pinDigit = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.0,
  );

  static const TextStyle onboardingTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle onboardingSubtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
}
