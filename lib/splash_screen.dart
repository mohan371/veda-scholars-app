import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/design_system/design_system.dart';
import 'app_root.dart';

/// Premium Splash Screen - Matching vedascholars.com branding
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _textFadeAnimation;
  bool _navigationTriggered = false;

  @override
  void initState() {
    super.initState();
    
    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    // Add listener to navigate when animation completes
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToHome();
      }
    });

    // Logo fade in (0-800ms)
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.32, curve: Curves.easeIn),
      ),
    );

    // Logo scale (0-800ms)
    _logoScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.32, curve: Curves.easeOutCubic),
      ),
    );

    // Text fade in (800ms-1600ms)
    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.64, curve: Curves.easeIn),
      ),
    );

    // Start animation safely
    try {
      _controller.forward();
    } catch (e) {
      debugPrint("Animation error: $e");
      // Fallback navigation if animation fails
      _navigateToHome();
    }

    // Safety fallback: Force navigation after 3.5 seconds if it hasn't happened
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted && !_navigationTriggered) {
        debugPrint("Splash: Safety timer triggered navigation");
        _navigateToHome();
      }
    });
  }

  void _navigateToHome() {
    if (_navigationTriggered) return;
    _navigationTriggered = true;

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AppRoot(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.hero, // Navy → Blue gradient
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated Logo
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _logoFadeAnimation.value,
                      child: Transform.scale(
                        scale: _logoScaleAnimation.value,
                        child: const Icon(
                          Icons.school,
                          size: 100,
                          color: AppColors.premiumGold,
                        ),
                      ),
                    );
                  },
                ),
                
                SizedBox(height: AppSpacing.xxxl),
                
                // Brand Name with fade animation
                AnimatedBuilder(
                  animation: _textFadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _textFadeAnimation.value,
                      child: Column(
                        children: [
                          Text(
                            'VEDA SCHOLARS',
                            style: AppTypography.displayLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                            ),
                          ),
                          SizedBox(height: AppSpacing.md),
                          Padding(
                            padding: AppSpacing.paddingHorizontalLg,
                            child: Text(
                              'Empowering Education to Employment',
                              style: AppTypography.bodyLarge.copyWith(
                                color: const Color.fromRGBO(255, 255, 255, 0.9), // white with 0.9 opacity
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
