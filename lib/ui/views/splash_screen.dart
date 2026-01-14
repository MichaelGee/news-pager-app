import 'package:flutter/material.dart';
import '../../core/constants.dart';

/// Splash screen shown during app initialization
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Matrix-style loading animation
            const Icon(
              Icons.notifications_active,
              size: 80,
              color: AppColors.matrixGreen,
            ),
            const SizedBox(height: 24),
            Text(
              '> ${AppStrings.appName.toUpperCase()}',
              style: const TextStyle(
                color: AppColors.matrixGreen,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                fontFamily: 'RobotoMono',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '> INITIALIZING SYSTEM...',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                color: AppColors.matrixGreen,
                backgroundColor: AppColors.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
