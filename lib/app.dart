import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/phone_screen.dart';
import 'screens/splash/splash_screen.dart';

class BudgetBeeApp extends ConsumerWidget {
  const BudgetBeeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'BudgetBee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Still checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Not signed in → Phone screen
          if (snapshot.data == null) {
            return const PhoneScreen();
          }
          // Signed in → go to Splash (which handles onboarding check)
          return const SplashScreen();
        },
      ),
    );
  }
}
