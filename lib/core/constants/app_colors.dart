import 'package:flutter/material.dart';

/// App color constants matching the Figma design
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryBlueLight = Color(0xFF3B82F6);
  static const Color primaryBlueDark = Color(0xFF1D4ED8);

  // Accent Colors
  static const Color ratingYellow = Color(0xFFF59E0B);
  static const Color favoriteRed = Color(0xFFEF4444);
  static const Color successGreen = Color(0xFF10B981);

  // Text Colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textBlue = Color(0xFF2563EB);

  // Background Colors
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF9FAFB);
  static const Color backgroundLightBlue = Color(0xFFDBEAFE);
  static const Color mapBackground = Color(0xFFE0EDFF);

  // Border Colors
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderMedium = Color(0xFFD1D5DB);

  // Button Colors
  static const Color buttonDisabled = Color(0xFF9CA3AF);

  // Card Colors
  static const Color cardShadow = Color(0x1A000000);

  // Gradient for primary button
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryBlueLight],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
