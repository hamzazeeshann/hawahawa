import 'package:flutter/material.dart';

class AppSettings {
  final int tempUnit;
  final int windSpeedUnit;
  final int distanceUnit;
  final int timeFormat;
  final int backgroundMode;
  final int autoHideUIDelay;
  final int apiRefreshFrequency;
  final String skyGradientTop;
  final String skyGradientBottom;

  const AppSettings({
    this.tempUnit = 0,
    this.windSpeedUnit = 0,
    this.distanceUnit = 0,
    this.timeFormat = 0,
    this.backgroundMode = 0,
    this.autoHideUIDelay = 5,
    this.apiRefreshFrequency = 15,
    this.skyGradientTop = '1A0B2E',
    this.skyGradientBottom = '8A2BE2',
  });

  AppSettings copyWith({
    int? tempUnit,
    int? windSpeedUnit,
    int? distanceUnit,
    int? timeFormat,
    int? backgroundMode,
    int? autoHideUIDelay,
    int? apiRefreshFrequency,
    String? skyGradientTop,
    String? skyGradientBottom,
  }) {
    return AppSettings(
      tempUnit: tempUnit ?? this.tempUnit,
      windSpeedUnit: windSpeedUnit ?? this.windSpeedUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      timeFormat: timeFormat ?? this.timeFormat,
      backgroundMode: backgroundMode ?? this.backgroundMode,
      autoHideUIDelay: autoHideUIDelay ?? this.autoHideUIDelay,
      apiRefreshFrequency: apiRefreshFrequency ?? this.apiRefreshFrequency,
      skyGradientTop: skyGradientTop ?? this.skyGradientTop,
      skyGradientBottom: skyGradientBottom ?? this.skyGradientBottom,
    );
  }

  Color getTopColor() {
    try {
      return Color(int.parse('FF' + skyGradientTop, radix: 16));
    } catch (e) {
      return const Color(0xFF1A0B2E);
    }
  }

  Color getBottomColor() {
    try {
      return Color(int.parse('FF' + skyGradientBottom, radix: 16));
    } catch (e) {
      return const Color(0xFF8A2BE2);
    }
  }
}
