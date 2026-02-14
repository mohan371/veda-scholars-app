import 'package:flutter/material.dart';

extension ResponsiveUtils on BuildContext {
  /// Screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Reference screen width (e.g., iPhone 14 Pro width)
  static const double _designWidth = 393.0;

  /// Scales a value based on the screen width relative to the design width.
  /// Useful for responsive padding, margins, and font sizes.
  double scale(double value) {
    return (value / _designWidth) * screenWidth;
  }
  
  /// Helper alias for scale
  double s(double value) => scale(value);
}
