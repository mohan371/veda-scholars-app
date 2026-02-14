import 'package:flutter/material.dart';

class AnimationUtils {
  static const Duration defaultDuration = Duration(milliseconds: 800);
  static const Curve defaultCurve = Curves.easeOutCubic;

  /// Creates a staggered animation controller for a list of items
  static List<Animation<double>> stagger(
    AnimationController controller,
    int count, {
    double itemDuration = 0.4,
    double overlap = 0.2, // 0.0 to 1.0
    Curve curve = defaultCurve,
  }) {
    return List.generate(count, (index) {
      final double totalStaggerTime = 1.0 - itemDuration;
      final double step = totalStaggerTime / (count > 1 ? count - 1 : 1);
      
      final double start = index * step;
      final double end = start + itemDuration;

      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          start.clamp(0.0, 1.0),
          end.clamp(0.0, 1.0),
          curve: curve,
        ),
      );
    });
  }

  /// Reusable Fade + Slide transition builder
  static Widget fadeSlide({
    required Animation<double> animation,
    required Widget child,
    Offset startOffset = const Offset(0, 0.15),
  }) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: startOffset,
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  /// Reusable Scale + Bounce transition builder
  static Widget bounceScale({
    required Animation<double> animation,
    required Widget child,
    double targetScale = 1.0,
  }) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.0, end: targetScale).animate(animation),
      child: child,
    );
  }
}
