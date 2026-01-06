import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/providers/settings_provider.dart';
import 'package:hawahawa/providers/customizer_provider.dart';
import 'package:hawahawa/providers/weather_provider.dart';
import 'package:hawahawa/widgets/weather_scene_renderer.dart';
import 'package:hawahawa/constants/visual_constants.dart';
import 'package:hawahawa/screens/weather_display_screen.dart';

class BackgroundEngine extends ConsumerWidget {
  const BackgroundEngine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final customPreset = ref.watch(customizerProvider);
    final weather = ref.watch(weatherProvider);
    final isZenMode = ref.watch(zenModeProvider);

    switch (settings.backgroundMode) {
      case 0:
        return RealtimeWeatherBackground(weather: weather, isZenMode: isZenMode);
      case 1:
        return CustomGradientBackground(preset: customPreset);
      case 2:
        return StaticLocationBackground(preset: customPreset);
      default:
        return CustomGradientBackground(preset: customPreset);
    }
  }
}

class RealtimeWeatherBackground extends StatelessWidget {
  final dynamic weather;
  final bool isZenMode;
  const RealtimeWeatherBackground({super.key, this.weather, this.isZenMode = false});

  @override
  Widget build(BuildContext context) {
    // Use WeatherSceneRenderer for full simulation
    if (weather?.current != null) {
      final current = weather.current;
      final weatherCode = current.values['weatherCode'] as int? ?? 1000;
      final windSpeed = (current.values['windSpeed'] as num?)?.toDouble() ?? 0.0;
      
      // Extract sunrise/sunset times
      DateTime? sunrise;
      DateTime? sunset;
      try {
        final sunriseStr = current.values['sunriseTime'];
        final sunsetStr = current.values['sunsetTime'];
        if (sunriseStr != null) sunrise = DateTime.parse(sunriseStr.toString());
        if (sunsetStr != null) sunset = DateTime.parse(sunsetStr.toString());
      } catch (e) {
        // Use defaults if parsing fails
      }

      // Determine if it's day or night
      final now = DateTime.now();
      bool isDay = true;
      if (sunrise != null && sunset != null) {
        isDay = now.isAfter(sunrise) && now.isBefore(sunset);
      }

      // Create weather state from API data
      final weatherState = VisualWeatherState.fromWeatherCode(
        weatherCode,
        isDay,
        windSpeed,
      );

      return SizedBox.expand(
        child: WeatherSceneRenderer(
          weatherState: weatherState,
          isZenMode: isZenMode,
          sunrise: sunrise,
          sunset: sunset,
        ),
      );
    }

    // Fallback to simple gradient if no weather data
    return SizedBox.expand(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.6, 1.0],
            colors: [
              Color(0xFF0B1020), // deep twilight top
              Color(0xFF2B1A44), // mid-sky
              Color(0xFF071028), // near-horizon
            ],
          ),
        ),
      ),
    );
  }
}

class CustomGradientBackground extends StatelessWidget {
  final dynamic preset;
  const CustomGradientBackground({super.key, required this.preset});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [preset.skyGradientTop, preset.skyGradientBottom],
        ),
      ),
    );
  }
}

class StaticLocationBackground extends StatelessWidget {
  final dynamic preset;
  const StaticLocationBackground({super.key, required this.preset});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [preset.skyGradientTop, preset.skyGradientBottom],
        ),
      ),
    );
  }
}

// WeatherEffectsPainter removed - now using WeatherSceneRenderer instead
