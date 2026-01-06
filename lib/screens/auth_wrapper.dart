import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/providers/auth_provider.dart';
import 'package:hawahawa/providers/settings_provider.dart';
import 'package:hawahawa/providers/location_provider.dart';
import 'package:hawahawa/screens/weather_display_screen.dart';
import 'package:hawahawa/screens/login_screen.dart';
import 'package:hawahawa/screens/startup_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return Scaffold(
        backgroundColor: kDarkPrimary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kDarkAccent, kDarkText],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(Icons.cloud, size: 60, color: kDarkPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Hawa Hawa',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Weather at your fingertips',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kDarkText.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  color: kDarkAccent,
                  strokeWidth: 4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (authState.isAuthenticated && authState.userProfile != null) {
      ref.read(settingsProvider.notifier).loadFromStorage();

      final location = ref.watch(locationProvider);
      if (location == null) {
        return const StartupScreen();
      }

      return const WeatherDisplayScreen();
    }

    return const StartupScreen();
  }
}