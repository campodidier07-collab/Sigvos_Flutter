import 'package:flutter/material.dart';

/// SIGVOS palette, sampled from the Laravel web application.
abstract final class AppColors {
  // Brand greens
  static const Color primary = Color(0xFF3BA776);
  static const Color primaryDark = Color(0xFF2B7A55);
  static const Color mint = Color(0xFF7DD3A8);
  static const Color mintSoft = Color(0xFFE4F5EB);
  static const Color mintBg = Color(0xFFF1FAF4);

  // Dark surfaces (navbar, benefits, footer)
  static const Color forest = Color(0xFF164E3B);
  static const Color forestDeep = Color(0xFF102A1F);
  static const Color footer = Color(0xFF0B1C15);
  static const Color forestCard = Color(0xFF1C3D2F);

  // Neutrals
  static const Color ink = Color(0xFF0F172A);
  static const Color body = Color(0xFF475569);
  static const Color muted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color inputFill = Color(0xFFF6F8FA);
  static const Color surface = Colors.white;

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEF2F2);
}
