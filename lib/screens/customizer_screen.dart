import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/providers/customizer_provider.dart';
import 'package:hawahawa/providers/auth_provider.dart';
import 'package:hawahawa/services/firebase_presets_service.dart';
import 'package:hawahawa/widgets/scene_panel.dart';
import 'package:hawahawa/screens/online_presets_screen.dart';

class CustomizerScreen extends ConsumerWidget {
  const CustomizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preset = ref.watch(customizerProvider);

    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: const Text('CUSTOMIZER'),
        backgroundColor: kDarkPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            onPressed: () {
              ref.read(customizerProvider.notifier).resetToDefault();
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Reset to default')));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScenePanel(
            minWidth: 200,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cloud Density',
                    style: TextStyle(color: kDarkText),
                  ),
                  Slider(
                    value: preset.cloudDensity,
                    onChanged: (v) => ref
                        .read(customizerProvider.notifier)
                        .setCloudDensity(v),
                    activeColor: kDarkAccent,
                    label: preset.cloudDensity.toStringAsFixed(2),
                  ),
                  Text(
                    'Value: ${preset.cloudDensity.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: 200,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rain Intensity',
                    style: TextStyle(color: kDarkText),
                  ),
                  Slider(
                    value: preset.rainIntensity,
                    onChanged: (v) => ref
                        .read(customizerProvider.notifier)
                        .setRainIntensity(v),
                    activeColor: kDarkAccent,
                    label: preset.rainIntensity.toStringAsFixed(2),
                  ),
                  Text(
                    'Value: ${preset.rainIntensity.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: 200,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Wind Speed Override',
                    style: TextStyle(color: kDarkText),
                  ),
                  Slider(
                    value: preset.windSpeedOverride,
                    min: 0,
                    max: 100,
                    onChanged: (v) =>
                        ref.read(customizerProvider.notifier).setWindSpeed(v),
                    activeColor: kDarkAccent,
                    label: preset.windSpeedOverride.toStringAsFixed(0),
                  ),
                  Text(
                    'Value: ${preset.windSpeedOverride.toStringAsFixed(0)} km/h',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: 200,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Particle Count',
                    style: TextStyle(color: kDarkText),
                  ),
                  Slider(
                    value: preset.particleCount,
                    min: 0,
                    max: 200,
                    onChanged: (v) => ref
                        .read(customizerProvider.notifier)
                        .setParticleCount(v),
                    activeColor: kDarkAccent,
                    label: preset.particleCount.toStringAsFixed(0),
                  ),
                  Text(
                    'Value: ${preset.particleCount.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: 200,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Animation Speed',
                    style: TextStyle(color: kDarkText),
                  ),
                  Slider(
                    value: preset.animationSpeed,
                    min: 0.1,
                    max: 3.0,
                    onChanged: (v) => ref
                        .read(customizerProvider.notifier)
                        .setAnimationSpeed(v),
                    activeColor: kDarkAccent,
                    label: preset.animationSpeed.toStringAsFixed(1),
                  ),
                  Text(
                    'Value: ${preset.animationSpeed.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 200,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gradient Colors',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Top Color (RGB)',
                    style: TextStyle(color: kDarkText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _buildRGBSliders(
                    preset.skyGradientTop,
                    (color) => ref
                        .read(customizerProvider.notifier)
                        .setSkyGradientTop(color),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 40,
                    decoration: BoxDecoration(
                      color: preset.skyGradientTop,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: kDarkAccent),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Bottom Color (RGB)',
                    style: TextStyle(color: kDarkText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _buildRGBSliders(
                    preset.skyGradientBottom,
                    (color) => ref
                        .read(customizerProvider.notifier)
                        .setSkyGradientBottom(color),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 40,
                    decoration: BoxDecoration(
                      color: preset.skyGradientBottom,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: kDarkAccent),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          preset.skyGradientTop,
                          preset.skyGradientBottom,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: kDarkAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              _showPresetNameDialog(context, ref, saveToFirebase: true);
            },
            icon: const Icon(Icons.cloud_upload),
            label: const Text('SAVE ONLINE PRESET'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kDarkAccent,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              _showPresetNameDialog(context, ref, saveToFirebase: false);
            },
            icon: const Icon(Icons.save),
            label: const Text('SAVE LOCAL PRESET'),
            style: OutlinedButton.styleFrom(
              foregroundColor: kDarkAccent,
              side: const BorderSide(color: kDarkAccent),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (c) => const OnlinePresetsScreen()),
              );
            },
            icon: const Icon(Icons.cloud_download),
            label: const Text('VIEW ONLINE PRESETS'),
            style: OutlinedButton.styleFrom(
              foregroundColor: kDarkAccent,
              side: const BorderSide(color: kDarkAccent),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  void _showPresetNameDialog(BuildContext context, WidgetRef ref, {required bool saveToFirebase}) {
    final nameController = TextEditingController();
    final authState = ref.read(authProvider);
    
    if (saveToFirebase && !authState.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to save online presets')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kDarkPrimary,
        title: Text(
          saveToFirebase ? 'Save Online Preset' : 'Save Local Preset',
          style: const TextStyle(color: kDarkText),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (saveToFirebase)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'This preset will be saved to Firebase and visible to your friends',
                  style: TextStyle(color: kDarkText.withOpacity(0.7), fontSize: 12),
                ),
              ),
            TextField(
              controller: nameController,
              style: const TextStyle(color: kDarkText),
              decoration: InputDecoration(
                hintText: 'Preset name',
                hintStyle: TextStyle(color: kDarkText.withValues(alpha: 0.5)),
                border: const OutlineInputBorder(),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: kDarkAccent),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: kDarkAccent)),
          ),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a preset name')),
                );
                return;
              }
              
              Navigator.pop(context);
              
              if (saveToFirebase) {
                try {
                  final preset = ref.read(customizerProvider);
                  final presetsService = ref.read(firebasePresetsServiceProvider);
                  await presetsService.savePreset(preset, name);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Preset "$name" saved to Firebase!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error saving preset: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } else {
                await ref
                    .read(customizerProvider.notifier)
                    .saveCurrentAsPreset(name);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Local preset "$name" saved!')),
                  );
                }
              }
            },
            child: const Text('Save', style: TextStyle(color: kDarkAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildRGBSliders(Color color, Function(Color) onColorChanged) {
    int r = (color.r * 255.0).round().clamp(0, 255);
    int g = (color.g * 255.0).round().clamp(0, 255);
    int b = (color.b * 255.0).round().clamp(0, 255);

    return Column(
      children: [
        // Red Slider
        Row(
          children: [
            const SizedBox(
              width: 40,
              child: Text(
                'R:',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: r.toDouble(),
                min: 0,
                max: 255,
                onChanged: (newR) {
                  onColorChanged(Color.fromARGB(255, newR.toInt(), g, b));
                },
                activeColor: Colors.red,
                inactiveColor: Colors.red.withValues(alpha: 0.3),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$r',
                style: const TextStyle(color: kDarkText, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        // Green Slider
        Row(
          children: [
            const SizedBox(
              width: 40,
              child: Text(
                'G:',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: g.toDouble(),
                min: 0,
                max: 255,
                onChanged: (newG) {
                  onColorChanged(Color.fromARGB(255, r, newG.toInt(), b));
                },
                activeColor: Colors.green,
                inactiveColor: Colors.green.withValues(alpha: 0.3),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$g',
                style: const TextStyle(color: kDarkText, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        // Blue Slider
        Row(
          children: [
            const SizedBox(
              width: 40,
              child: Text(
                'B:',
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: b.toDouble(),
                min: 0,
                max: 255,
                onChanged: (newB) {
                  onColorChanged(Color.fromARGB(255, r, g, newB.toInt()));
                },
                activeColor: Colors.blue,
                inactiveColor: Colors.blue.withValues(alpha: 0.3),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$b',
                style: const TextStyle(color: kDarkText, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
