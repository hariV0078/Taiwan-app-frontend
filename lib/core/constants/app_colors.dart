import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core Background - 70% Primary (Base)
  static const Color background = Color(0xFFF8FAFC); // Requested #F8FAFC
  static const Color surface = Color(0xFFFFFFFF); // Clean white for surfaces
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardElevated = Color(0xFFF1F5F9); // Slightly elevated

  // Brand Colors
  static const Color primary = Color(0xFFE11D48); // Vibrant Red Action
  static const Color primaryDark = Color(0xFFBE123C); // Darker Red
  static const Color primaryLight = Color(0xFFFB7185); // Lighter Red
  static const Color secondary = Color(0xFF94A3B8); // Contrast 20%
  static const Color accent = Color(0xFFF43F5E); // Bright Red Accent
  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // MQS Tier Colors
  static const Color mqsHigh = Color(0xFF10B981);   // >=75
  static const Color mqsMedium = Color(0xFFF59E0B); // 50-74
  static const Color mqsLow = Color(0xFFEF4444);    // <50

  // Text
  static const Color textPrimary = Color(0xFF1E293B); // Deep navy-grey
  static const Color textSecondary = Color(0xFF94A3B8); // Contrast 20% - #94A3B8
  static const Color textMuted = Color(0xFFCBD5E1); // Lighter text for hints

  // Border
  static const Color border = Color(0xFFE2E8F0); // Very light, soft border
  static const Color borderActive = Color(0xFFE11D48);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFBE123C), Color(0xFFE11D48)], // Red gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Card gradient using pastel shades
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFFF1F2)], // Very soft, subtle pink/red tint
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)], // Updated for light background
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient auctionGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status Colors
  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'OPEN':
        return const Color(0xFF94A3B8); // Chrome/Silver
      case 'BUYER_INTERESTED':
        return secondary;
      case 'PRICE_PROPOSED':
        return warning;
      case 'PRICE_COUNTERED':
        return Color(0xFFF97316);
      case 'AGREED':
        return success;
      case 'LOCKED':
        return Color(0xFF8B5CF6);
      case 'COMPLETED':
        return Color(0xFF6EE7B7);
      case 'DISPUTED':
        return error;
      case 'REVERSE_AUCTION':
        return Color(0xFFDB2777);
      default:
        return textSecondary;
    }
  }
}
