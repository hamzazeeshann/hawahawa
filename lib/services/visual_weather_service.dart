import 'package:flutter/material.dart';
import 'package:hawahawa/constants/visual_constants.dart';
import 'package:hawahawa/models/weather_model.dart';

/// Service to convert real weather data to visual representation
class VisualWeatherService {
  /// Convert OpenMeteo weather response to visual state
  static VisualWeatherState fromWeatherData({
    required WeatherData data,
    required bool isDay,
    DateTime? sunrise,
    DateTime? sunset,
  }) {
    // Extract values from the WeatherData map
    final weatherCode = (data.values['weatherCode'] as num?)?.toInt() ?? 0;
    final condition = weatherCode.toCondition();
    final temperature =
        (data.values['temperature'] as num?)?.toDouble() ?? 15.0;
    final windSpeed = (data.values['windSpeed'] as num?)?.toDouble() ?? 0.0;
    final cloudCover =
        ((data.values['cloudCover'] as num?)?.toDouble() ?? 0) / 100.0;
    final visibility = (data.values['visibility'] as num?)?.toDouble() ?? 100.0;
    final precipProbability =
        (data.values['precipitationProbability'] as num?)?.toInt() ?? 0;

    // Determine intensity based on weather type
    final intensity = _getIntensity(condition, precipProbability);

    // Get sky gradients based on condition and time of day
    final (skyTop, skyBottom) = _getSkyGradients(condition, isDay);

    return VisualWeatherState(
      condition: condition,
      isDay: isDay,
      cloudCover: cloudCover,
      visibility: visibility.clamp(0.0, 100.0),
      windSpeed: windSpeed,
      temperature: temperature,
      skyGradientTop: skyTop,
      skyGradientBottom: skyBottom,
      intensity: intensity,
    );
  }

  /// Determine particle intensity (0-3) based on weather
  static int _getIntensity(WeatherCondition condition, int precipProbability) {
    return switch (condition) {
      WeatherCondition.clear || WeatherCondition.unknown => 0,
      WeatherCondition.cloudy => 0,
      WeatherCondition.foggy => 1,
      WeatherCondition.rainy =>
        (precipProbability > 75)
            ? 3
            : (precipProbability > 50)
            ? 2
            : 1,
      WeatherCondition.snowy =>
        (precipProbability > 75)
            ? 3
            : (precipProbability > 50)
            ? 2
            : 1,
      WeatherCondition.stormy => 3,
    };
  }

  /// Get sky gradient colors based on weather and time
  static (Color, Color) _getSkyGradients(
    WeatherCondition condition,
    bool isDay,
  ) {
    if (isDay) {
      return switch (condition) {
        WeatherCondition.clear => (
          AppColors.skyDayClear,
          AppColors.skyDayClear,
        ),
        WeatherCondition.cloudy || WeatherCondition.foggy => (
          AppColors.skyDayCloudyTop,
          AppColors.skyDayCloudyBottom,
        ),
        WeatherCondition.rainy || WeatherCondition.stormy => (
          const Color(0xFF4A4E69),
          const Color(0xFF7D8AA8),
        ),
        WeatherCondition.snowy => (
          const Color(0xFF6B7280),
          const Color(0xFF9CA3AF),
        ),
        WeatherCondition.unknown => (
          AppColors.skyDayClear,
          AppColors.skyDayClear,
        ),
      };
    } else {
      // Night skies
      return switch (condition) {
        WeatherCondition.clear => (
          AppColors.skyNightClear,
          AppColors.skyNightClear,
        ),
        WeatherCondition.cloudy ||
        WeatherCondition.foggy ||
        WeatherCondition.snowy => (
          AppColors.skyNightCloudyTop,
          AppColors.skyNightCloudyBottom,
        ),
        WeatherCondition.rainy || WeatherCondition.stormy => (
          const Color(0xFF0F1419),
          const Color(0xFF1A1F2E),
        ),
        WeatherCondition.unknown => (
          AppColors.skyNightClear,
          AppColors.skyNightClear,
        ),
      };
    }
  }

  /// Get sunset/sunrise times from weather data
  static (DateTime, DateTime)? getSunTimes(WeatherData data) {
    try {
      final sunriseStr = data.values['sunriseTime'] as String?;
      final sunsetStr = data.values['sunsetTime'] as String?;

      if (sunriseStr != null && sunsetStr != null) {
        final sunrise = DateTime.parse(sunriseStr);
        final sunset = DateTime.parse(sunsetStr);
        return (sunrise, sunset);
      }
    } catch (_) {
      // Ignore parsing errors
    }
    return null;
  }
}
