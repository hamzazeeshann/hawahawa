import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:hawahawa/models/customizer_model.dart';

class CustomizerNotifier extends StateNotifier<CustomPreset> {
  CustomizerNotifier() : super(const CustomPreset()) {
    _loadPresets();
  }

  List<Map<String, dynamic>> presets = [];

  Future<void> _loadPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final presetsJson = prefs.getString('customizer_presets');
      if (presetsJson != null) {
        final List<dynamic> decoded = jsonDecode(presetsJson);
        presets = decoded.map((p) => Map<String, dynamic>.from(p)).toList();
      }
    } catch (e) {
      print('Load presets error: $e');
    }
  }

  Future<void> _savePresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final presetsJson = jsonEncode(presets);
      await prefs.setString('customizer_presets', presetsJson);
    } catch (e) {
      print('Save presets error: $e');
    }
  }

  void resetToDefault() => state = const CustomPreset();

  void setCloudDensity(double v) => state = state.copyWith(cloudDensity: v);
  void setRainIntensity(double v) => state = state.copyWith(rainIntensity: v);
  void setWindSpeed(double v) => state = state.copyWith(windSpeedOverride: v);
  void setParticleCount(double v) => state = state.copyWith(particleCount: v);
  void setAnimationSpeed(double v) => state = state.copyWith(animationSpeed: v);
  void setSkyGradientTop(Color c) => state = state.copyWith(skyGradientTop: c);
  void setSkyGradientBottom(Color c) =>
      state = state.copyWith(skyGradientBottom: c);

  Future<void> saveCurrentAsPreset(String name) async {
    try {
      final presetMap = {
        ...state.toMap(),
        'name': name,
        'timestamp': DateTime.now().toIso8601String(),
      };
      presets.add(presetMap);
      await _savePresets();
    } catch (e) {
      print('Save preset error: $e');
    }
  }

  Future<void> loadPresetByIndex(int index) async {
    try {
      if (index >= 0 && index < presets.length) {
        state = CustomPreset.fromMap(presets[index]);
      }
    } catch (e) {
      print('Load preset error: $e');
    }
  }

  void loadPreset(CustomPreset preset) {
    state = preset;
  }

  Future<void> deletePresetByIndex(int index) async {
    try {
      if (index >= 0 && index < presets.length) {
        presets.removeAt(index);
        await _savePresets();
      }
    } catch (e) {
      print('Delete preset error: $e');
    }
  }
}

final customizerProvider =
    StateNotifierProvider<CustomizerNotifier, CustomPreset>((ref) {
      return CustomizerNotifier();
    });
