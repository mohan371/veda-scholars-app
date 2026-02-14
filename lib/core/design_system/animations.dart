import 'package:flutter/material.dart';

/// Veda Scholars Premium Animation System
class AppAnimations {
  AppAnimations._();

  // Duration Presets
  static const Duration instant = Duration(milliseconds: 0);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
  static const Duration slower = Duration(milliseconds: 500);
  static const Duration splash = Duration(milliseconds: 2500);

  // Curves
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeInCubic = Curves.easeInCubic;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve elasticOut = Curves.elasticOut;

  // Page Transition Builder
  static Widget fadeSlideTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const begin = Offset(0.0, 0.03);
    const end = Offset.zero;
    const curve = Curves.easeOutCubic;

    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
    var offsetAnimation = animation.drive(tween);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: offsetAnimation,
        child: child,
      ),
    );
  }

  // Scale Transition Builder
  static Widget scaleTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: easeOutCubic),
      ),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  // Stagger Animation Helper
  static List<Animation<double>> createStaggeredAnimations({
    required AnimationController controller,
    required int count,
    Duration? delay,
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
  }) {
    final staggerDelay = delay ?? const Duration(milliseconds: 50);
    final animDuration = duration ?? normal;

    return List.generate(count, (index) {
      final start = (staggerDelay.inMilliseconds * index) / controller.duration!.inMilliseconds;
      final end = start + (animDuration.inMilliseconds / controller.duration!.inMilliseconds);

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

  // Shimmer Animation
  static Animation<double> createShimmerAnimation(AnimationController controller) {
    return Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: controller, curve: Curves.linear),
    );
  }

  // Pulse Animation
  static Animation<double> createPulseAnimation(AnimationController controller) {
    return Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeInOut),
    );
  }

  // Shake Animation
  static Animation<double> createShakeAnimation(AnimationController controller) {
    return TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: controller, curve: Curves.elasticOut));
  }
}

/// Animated Widget Wrappers
class AnimatedPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double scale;

  const AnimatedPressable({
    super.key,
    required this.child,
    this.onPressed,
    this.scale = 0.95,
  });

  @override
  State<AnimatedPressable> createState() => _AnimatedPressableState();
}

class _AnimatedPressableState extends State<AnimatedPressable> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? widget.scale : 1.0,
        duration: AppAnimations.fast,
        curve: AppAnimations.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
