import 'package:flutter/material.dart';

/// Canvas configuration for pixel-perfect rendering
class CanvasConfig {
  static const double canvasWidth = 320.0;
  static const double canvasHeight = 426.0;
}

/// Weather condition enumeration
enum WeatherCondition {
  clear,
  cloudy,
  rainy,
  snowy,
  foggy,
  stormy,
}

/// Visual state for weather rendering
class VisualWeatherState {
  final WeatherCondition condition;
  final bool isDay;
  final double windSpeed;
  final double intensity;
  final Color skyGradientTop;
  final Color skyGradientBottom;
  final double cloudCover;
  final double visibility;

  const VisualWeatherState({
    required this.condition,
    required this.isDay,
    this.windSpeed = 0.0,
    this.intensity = 1.0,
    required this.skyGradientTop,
    required this.skyGradientBottom,
    this.cloudCover = 0.5,
    this.visibility = 100.0,
  });

  factory VisualWeatherState.fromWeatherCode(
    int weatherCode,
    bool isDay,
    double windSpeed,
  ) {
    WeatherCondition condition;
    double intensity = 1.0;

    // Map weather codes to conditions
    if (weatherCode >= 4000 && weatherCode < 5000) {
      condition = WeatherCondition.rainy;
      intensity = weatherCode >= 4200 ? 0.5 : 1.0;
    } else if (weatherCode >= 5000 && weatherCode < 6000) {
      condition = WeatherCondition.snowy;
      intensity = weatherCode >= 5100 ? 0.5 : 1.0;
    } else if (weatherCode >= 8000) {
      condition = WeatherCondition.stormy;
    } else if (weatherCode >= 2000 && weatherCode < 3000) {
      condition = WeatherCondition.foggy;
    } else if (weatherCode >= 1100 && weatherCode < 1200) {
      condition = WeatherCondition.cloudy;
    } else {
      condition = WeatherCondition.clear;
    }

    // Sky gradients based on day/night and weather
    Color skyTop, skyBottom;
    if (isDay) {
      switch (condition) {
        case WeatherCondition.clear:
          skyTop = const Color(0xFF87CEEB);
          skyBottom = const Color(0xFFE0F6FF);
          break;
        case WeatherCondition.cloudy:
          skyTop = const Color(0xFF9CB4C4);
          skyBottom = const Color(0xFFD0D8DC);
          break;
        case WeatherCondition.rainy:
        case WeatherCondition.stormy:
          skyTop = const Color(0xFF5A6A7A);
          skyBottom = const Color(0xFF8A9AA8);
          break;
        case WeatherCondition.snowy:
          skyTop = const Color(0xFFC5D5E0);
          skyBottom = const Color(0xFFE8F0F5);
          break;
        case WeatherCondition.foggy:
          skyTop = const Color(0xFFB0B8C0);
          skyBottom = const Color(0xFFD8DCE0);
          break;
      }
    } else {
      switch (condition) {
        case WeatherCondition.clear:
          skyTop = const Color(0xFF0A1628);
          skyBottom = const Color(0xFF1E2A3A);
          break;
        case WeatherCondition.cloudy:
          skyTop = const Color(0xFF1A2030);
          skyBottom = const Color(0xFF2A3544);
          break;
        case WeatherCondition.rainy:
        case WeatherCondition.stormy:
          skyTop = const Color(0xFF0D1520);
          skyBottom = const Color(0xFF1D2530);
          break;
        case WeatherCondition.snowy:
          skyTop = const Color(0xFF253040);
          skyBottom = const Color(0xFF354050);
          break;
        case WeatherCondition.foggy:
          skyTop = const Color(0xFF2A3240);
          skyBottom = const Color(0xFF3A4250);
          break;
      }
    }

    return VisualWeatherState(
      condition: condition,
      isDay: isDay,
      windSpeed: windSpeed,
      intensity: intensity,
      skyGradientTop: skyTop,
      skyGradientBottom: skyBottom,
      cloudCover: condition == WeatherCondition.cloudy ? 0.8 : (condition == WeatherCondition.foggy ? 0.6 : 0.3),
      visibility: condition == WeatherCondition.foggy ? 30.0 : (condition == WeatherCondition.rainy ? 50.0 : 100.0),
    );
  }
}

/// App color constants
class AppColors {
  static const Color groundSummer = Color(0xFF8BC34A);
  static const Color groundWinter = Color(0xFFE8F5E9);
  static const Color groundAutumn = Color(0xFFFF9800);
  static const Color groundNight = Color(0xFF1A2030);
  static const Color uiBackground = Color(0xFF0D1117);
  static const Color fogGray = Color(0xFFB0B8C0);
}
