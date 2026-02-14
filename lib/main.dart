import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';

import 'core/providers/theme_provider.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/university/presentation/university_provider.dart';
import 'features/application/presentation/application_provider.dart';
import 'features/dashboard/presentation/admin_provider.dart';
import 'features/notification/presentation/notification_provider.dart';
import 'features/subscription/presentation/subscription_provider.dart';
import 'features/chat/presentation/chat_provider.dart';
import 'features/support/presentation/support_provider.dart';
import 'splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UniversityProvider()),
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SupportProvider()),
      ],
      child: const VedaScholarsApp(),
    ),
  );
}

class VedaScholarsApp extends StatelessWidget {
  const VedaScholarsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Veda Scholars',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const SplashScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
