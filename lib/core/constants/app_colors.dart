import 'package:flutter/material.dart';

/// App color palette (matches the design canvas).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0B1F3A); // deep navy
  static const Color primaryLight = Color(0xFF12305A);
  static const Color primaryBorder = Color(0xFF1E4374);
  static const Color primaryMuted = Color(0xFF2C4C78);
  static const Color accent = Color(0xFF34D399); // brand green
  static const Color link = Color(0xFF1D4ED8);
  static const Color linkLight = Color(0xFFDCE7FC);
  static const Color iconBg = Color(0xFFE6EEFB);

  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color successText = Color(0xFF047857); // readable green for text on white
  static const Color onAccent = Color(0xFF063B2A); // dark text on the brand green
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFFF7E6);
  static const Color error = Color(0xFFDC2626);
  static const Color locked = Color(0xFF6B7686);

  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E7EF);
  static const Color inputBorder = Color(0xFFD5DCE6);

  static const Color textPrimary = Color(0xFF0B1F3A);
  static const Color textSecondary = Color(0xFF556275);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnPrimaryMuted = Color(0xFF9FB3D1);
  static const Color textHint = Color(0xFF6B7686);
}
