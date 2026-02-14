import 'package:flutter/material.dart';

/// Veda Scholars Official Brand Colors (from vedascholars.com)
class AppColors {
  AppColors._();

  // PRIMARY BRAND COLORS
  static const Color primaryNavy = Color(0xFF0B1F3A); // Exact website navy
  static const Color secondaryBlue = Color(0xFF1F3C88); // Secondary blue
  static const Color secondaryBlueEnd = Color(0xFF283E90); // Gradient end
  static const Color premiumGold = Color(0xFFC6A24F); // Exact website gold
  
  // Backward compatibility aliases
  static const Color accentGold = premiumGold; // Alias for old code
  static const Color secondaryIndigo = secondaryBlue; // Alias for old code
  static const Color background = backgroundLight; // Alias for old code
  static const Color gold = premiumGold; // Alias for old code
  
  // GOLD GRADIENT (for buttons)
  static const Color goldGradientStart = Color(0xFFD4AF37);
  static const Color goldGradientEnd = Color(0xFFC6A24F);

  // BACKGROUNDS
  static const Color backgroundLight = Color(0xFFFAFAFA); // Soft light grey
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF0A1628);

  // SURFACE COLORS
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A2332);
  static const Color surfaceGlass = Color(0x1AFFFFFF); // Glassmorphism
  
  // TEXT COLORS
  static const Color textPrimary = Color(0xFF0B1F3A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnGold = Color(0xFF0B1F3A);
  static const Color textGoldHighlight = Color(0xFFC6A24F);

  // SEMANTIC COLORS
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // BORDER COLORS
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);
  static const Color borderDark = Color(0xFF334155); // Dark border
  static const Color borderGold = Color(0xFFC6A24F);
  static const Color borderGlass = Color(0x33FFFFFF); // For glassmorphism

  // SHIMMER COLORS
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF1F5F9);

  // OVERLAY COLORS
  static const Color overlayDark = Color(0x80000000);
  static const Color overlayLight = Color(0x1A000000);
  static const Color overlayGradient = Color(0xCC0B1F3A); // For hero sections
}
