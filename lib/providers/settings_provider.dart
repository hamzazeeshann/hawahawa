import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hawahawa/models/settings_model.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings());

  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = AppSettings(
        tempUnit: prefs.getInt('tempUnit') ?? 0,
        windSpeedUnit: prefs.getInt('windSpeedUnit') ?? 0,
        distanceUnit: prefs.getInt('distanceUnit') ?? 0,
        timeFormat: prefs.getInt('timeFormat') ?? 0,
        backgroundMode: prefs.getInt('backgroundMode') ?? 0,
        autoHideUIDelay: prefs.getInt('autoHideUIDelay') ?? 5,
        apiRefreshFrequency: prefs.getInt('apiRefreshFrequency') ?? 15,
        skyGradientTop: prefs.getString('skyGradientTop') ?? '1A0B2E',
        skyGradientBottom: prefs.getString('skyGradientBottom') ?? '8A2BE2',
      );
    } catch (e) {
      debugPrint('Settings load error: $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('tempUnit', state.tempUnit);
      await prefs.setInt('windSpeedUnit', state.windSpeedUnit);
      await prefs.setInt('distanceUnit', state.distanceUnit);
      await prefs.setInt('timeFormat', state.timeFormat);
      await prefs.setInt('backgroundMode', state.backgroundMode);
      await prefs.setInt('autoHideUIDelay', state.autoHideUIDelay);
      await prefs.setInt('apiRefreshFrequency', state.apiRefreshFrequency);
      await prefs.setString('skyGradientTop', state.skyGradientTop);
      await prefs.setString('skyGradientBottom', state.skyGradientBottom);
    } catch (e) {
      debugPrint('Settings save error: $e');
    }
  }

  void setTempUnit(int unit) {
    state = state.copyWith(tempUnit: unit);
    _save();
  }

  void setWindSpeedUnit(int unit) {
    state = state.copyWith(windSpeedUnit: unit);
    _save();
  }

  void setDistanceUnit(int unit) {
    state = state.copyWith(distanceUnit: unit);
    _save();
  }

  void setTimeFormat(int format) {
    state = state.copyWith(timeFormat: format);
    _save();
  }

  void setBackgroundMode(int mode) {
    state = state.copyWith(backgroundMode: mode);
    _save();
  }

  void setAutoHideUIDelay(int seconds) {
    state = state.copyWith(autoHideUIDelay: seconds);
    _save();
  }

  void setApiRefreshFrequency(int minutes) {
    state = state.copyWith(apiRefreshFrequency: minutes);
    _save();
  }

  void setGradientColors(String topColor, String bottomColor) {
    state = state.copyWith(
      skyGradientTop: topColor,
      skyGradientBottom: bottomColor,
    );
    _save();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier();
});
