import 'package:flutter/material.dart';

/// Premium Page Route with Smooth Fade + Slide Transition
/// 
/// Use this for all navigation instead of MaterialPageRoute
class PremiumPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;
  final Curve curve;

  PremiumPageRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOutCubic,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Fade animation
            final fadeAnimation = Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: curve,
              ),
            );

            // Slide animation
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: curve,
              ),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: SlideTransition(
                position: slideAnimation,
                child: child,
              ),
            );
          },
        );
}

/// Premium Fade Route - Fade Only
class PremiumFadeRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  PremiumFadeRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 250),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        );
}

/// Premium Scale Route - Scale + Fade
class PremiumScaleRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final Duration duration;

  PremiumScaleRoute({
    required this.page,
    this.duration = const Duration(milliseconds: 300),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scaleAnimation = Tween<double>(
              begin: 0.95,
              end: 1.0,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
            );

            final fadeAnimation = Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: ScaleTransition(
                scale: scaleAnimation,
                child: child,
              ),
            );
          },
        );
}

/// Helper extension for easy navigation
extension PremiumNavigation on BuildContext {
  Future<T?> pushPremium<T>(Widget page) {
    return Navigator.push<T>(
      this,
      PremiumPageRoute<T>(page: page),
    );
  }

  Future<T?> pushPremiumFade<T>(Widget page) {
    return Navigator.push<T>(
      this,
      PremiumFadeRoute<T>(page: page),
    );
  }

  Future<T?> pushPremiumScale<T>(Widget page) {
    return Navigator.push<T>(
      this,
      PremiumScaleRoute<T>(page: page),
    );
  }

  Future<T?> pushReplacementPremium<T, TO>(Widget page) {
    return Navigator.pushReplacement<T, TO>(
      this,
      PremiumPageRoute<T>(page: page),
    );
  }
}
