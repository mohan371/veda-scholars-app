import 'package:flutter/material.dart';

/// Veda Scholars Official Brand Gradients (from vedascholars.com)
class AppGradients {
  AppGradients._();

  // HERO GRADIENT (Navy → Blue) - Main website hero section
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B1F3A), // Primary Navy
      Color(0xFF1F3C88), // Secondary Blue
      Color(0xFF283E90), // Secondary Blue End
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // Backward compatibility alias
  static const LinearGradient primary = hero;
  static const LinearGradient accent = goldButton; // Alias for accent gradient
  static const LinearGradient gold = goldButton; // Alias for backward compatibility

  // GOLD BUTTON GRADIENT - Premium gold buttons
  static const LinearGradient goldButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4AF37), // Light gold
      Color(0xFFC6A24F), // Premium gold
    ],
  );

  // REVERSE GOLD GRADIENT - For hover states
  static const LinearGradient goldButtonHover = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC6A24F), // Premium gold
      Color(0xFFD4AF37), // Light gold
    ],
  );

  // GLASSMORPHISM OVERLAY - For frosted glass effects
  static const LinearGradient glassOverlay = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x1AFFFFFF),
      Color(0x0DFFFFFF),
    ],
  );

  // DARK OVERLAY - For hero sections with background images
  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xCC0B1F3A), // Dark navy overlay
      Color(0xE60B1F3A), // Darker at bottom
    ],
  );

  // SUBTLE GRADIENT - For cards and surfaces
  static const LinearGradient subtleLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFAFAFA),
    ],
  );

  // SUCCESS GRADIENT
  static const LinearGradient success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF22C55E),
      Color(0xFF16A34A),
    ],
  );

  // ERROR GRADIENT
  static const LinearGradient error = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFEF4444),
      Color(0xFFDC2626),
    ],
  );

  // SHIMMER GRADIENT - For loading states
  static const LinearGradient shimmer = LinearGradient(
    begin: Alignment(-1.0, -0.5),
    end: Alignment(1.0, 0.5),
    colors: [
      Color(0xFFE2E8F0),
      Color(0xFFF1F5F9),
      Color(0xFFE2E8F0),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  // NAVY GRADIENT - Alternative primary gradient
  static const LinearGradient navy = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0B1F3A),
      Color(0xFF0A1628),
    ],
  );
}
