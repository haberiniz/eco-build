import 'package:flutter/material.dart';

/// Single source of truth for the brand palette.
/// Every screen imports this file – no more local `AppColors` copies.
class AppColors {
  AppColors._();

  // Core palette
  static const cream = Color(0xFFF7F3E8);
  static const charcoal = Color(0xFF26332A);
  static const sage = Color(0xFFA8BFA5);
  static const leaf = Color(0xFF4F7D52);

  // Derived tones (computed from the palette, nothing new introduced)
  static final surface = Color.alphaBlend(
    Colors.white.withValues(alpha: .62),
    cream,
  );
  static final sageSoft = Color.alphaBlend(
    sage.withValues(alpha: .22),
    cream,
  );
  static final border = sage.withValues(alpha: .55);
  static final muted = charcoal.withValues(alpha: .62);
  static final faint = charcoal.withValues(alpha: .42);
}

/// Radii used across the app so shapes stay consistent.
class AppRadius {
  AppRadius._();
  static const double card = 24;
  static const double field = 18;
  static const double pill = 999;
}

/// Type scale. One family (system), clear weights and tight tracking on titles.
class AppText {
  AppText._();

  static const display = TextStyle(
    fontSize: 30,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColors.charcoal,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: AppColors.charcoal,
  );
  static const section = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.charcoal,
  );
  static const body = TextStyle(
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.charcoal,
  );
  static TextStyle get caption => TextStyle(
        fontSize: 13,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: AppColors.muted,
      );
}