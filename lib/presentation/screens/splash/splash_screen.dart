// lib/presentation/screens/splash/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/presentation/providers/auth_provider.dart';
import 'package:taskvault/presentation/screens/auth/login_screen.dart';
import 'package:taskvault/presentation/screens/tasks/task_home_screen.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!_navigated && auth.status != AuthStatus.initial) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_navigated) {
              _navigated = true;
              final route = auth.isAuthenticated
                  ? const TaskHomeScreen()
                  : const LoginScreen();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => route),
              );
            }
          });
        }

        return Scaffold(
          backgroundColor: AppColors.primary,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.accent,
                    size: 40,
                  ),
                )
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut),
                const SizedBox(height: 24),
                Text(
                  'TaskVault',
                  style: Theme.of(context).textTheme.displayLarge,
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 8),
                Text(
                  'Manage tasks brilliantly',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 400.ms),
                const SizedBox(height: 60),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2.5,
                  ),
                ).animate().fadeIn(delay: 700.ms),
              ],
            ),
          ),
        );
      },
    );
  }
}