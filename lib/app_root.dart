import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/shell/app_shell.dart';
import 'onboarding_screen.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _checkingOnboarding = true;
  bool _onboardingComplete = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
    // Check auth status on app start - capture provider before async gap
    final authProvider = context.read<AuthProvider>();
    Future.microtask(() {
      authProvider.checkAuthStatus();
    });
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final complete = prefs.getBool('onboarding_complete') ?? false;
    setState(() {
      _onboardingComplete = complete;
      _checkingOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show spinner only while checking SharedPreferences (instant, local)
    if (_checkingOnboarding) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_onboardingComplete) {
      return const OnboardingScreen();
    }

    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // Show spinner only during startup session restore (not during login)
        if (auth.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        final role = auth.user?.role;

        if (role == 'student') {
          return const StudentShell();
        } else if (role == 'partner') {
          return const PartnerShell();
        } else if (role == 'admin') {
          return const AdminShell();
        } else {
          // Fallback
          return const LoginScreen();
        }
      },
    );
  }
}
