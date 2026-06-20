import 'package:flutter/material.dart';

/// Centralised color palette for AI Story Buddy.
/// Derived from the Stitch "Lumina Kids" DESIGN.md spec.
/// All colours are defined here — never hardcode hex values in widgets.
abstract final class AppColors {
  // ── Brand (from DESIGN.md) ──────────────────────────────────────────────
  static const Color primaryYellow = Color(0xFFFFD93D);     // Sun-Yellow
  static const Color primaryYellowDark = Color(0xFF725E00);  // on-primary-container
  static const Color secondaryBlue = Color(0xFF4C96FE);     // Sky-Blue
  static const Color secondaryBlueDark = Color(0xFF002E60); // on-secondary-container
  static const Color tertiaryGreen = Color(0xFF006E29);     // Playful Green
  static const Color tertiaryGreenLight = Color(0xFF8FF199); // tertiary-container

  // ── Background ─────────────────────────────────────────────────────────
  static const Color background = Color(0xFFD6E3FF);        // Soft light blue
  static const Color surface = Color(0xFFF9F9F9);           // Off-white
  static const Color surfaceContainer = Color(0xFFEEEEEE);

  // ── Buddy Character ────────────────────────────────────────────────────
  static const Color buddyPrimary = Color(0xFF705D00);       // Dark olive (on-primary text)
  static const Color buddyGlow = Color(0xFFBBB8FF);
  static const Color buddyHappy = Color(0xFFFFD93D);
  static const Color buddyEyes = Color(0xFF2D3142);

  // ── Story Card ─────────────────────────────────────────────────────────
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFF4C96FE);        // Sky-Blue border
  static const Color cardShadow = Color(0x334C96FE);

  // ── Quiz ───────────────────────────────────────────────────────────────
  static const Color optionDefault = Color(0xFFFFFFFF);
  static const Color optionSelected = Color(0xFFEEECFF);
  static const Color optionCorrect = Color(0xFF4C96FE);      // Blue filled
  static const Color optionWrong = Color(0xFFFFE0E0);        // Light pink
  static const Color optionBorderDefault = Color(0xFFE0E0E0);
  static const Color optionBorderSelected = Color(0xFF4C96FE);
  static const Color optionBorderCorrect = Color(0xFF4C96FE);
  static const Color optionBorderWrong = Color(0xFFB71C1C);  // Dark red border

  // ── Feedback ───────────────────────────────────────────────────────────
  static const Color successGreen = Color(0xFF006E29);
  static const Color errorRed = Color(0xFFB71C1C);
  static const Color warningAmber = Color(0xFFFFD93D);

  // ── Text ───────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF1A1C1C);          // on-surface
  static const Color textOlive = Color(0xFF4D4633);          // on-surface-variant
  static const Color textMedium = Color(0xFF6B7280);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textHint = Color(0xFFADB5BD);
  static const Color textOnYellow = Color(0xFF554500);       // on-primary-fixed-variant

  // ── Button ─────────────────────────────────────────────────────────────
  static const Color buttonPrimary = Color(0xFFFFD93D);      // Sun-Yellow
  static const Color buttonPrimaryDark = Color(0xFFE8C426);
  static const Color buttonPrimaryText = Color(0xFF554500);  // Dark olive text on yellow

  // ── Bottom Nav ─────────────────────────────────────────────────────────
  static const Color navBackground = Color(0xFFF9F9F9);
  static const Color navActiveBackground = Color(0xFFFFD93D);
  static const Color navInactiveText = Color(0xFF6B7280);

  // ── Confetti Colors ────────────────────────────────────────────────────
  static const List<Color> confettiColors = [
    Color(0xFFFFD93D),
    Color(0xFF06D6A0),
    Color(0xFFEF476F),
    Color(0xFF4C96FE),
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFFFFFFFF),
  ];
}
