import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/widgets/scene_panel.dart';

class OnlinePresetsScreen extends ConsumerWidget {
  const OnlinePresetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: const Text('ONLINE PRESETS (Firebase Placeholder)'),
        backgroundColor: kDarkPrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ScenePanel(
            minWidth: 200,
            minHeight: 300,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off,
                    color: kDarkText.withValues(alpha: 0.3),
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'FIREBASE INTEGRATION',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Firebase authentication and cloud storage\nhave been removed from this build.\n\nUse the Customizer to create and save\nlocal weather presets instead.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.palette),
                    label: const Text('GO TO CUSTOMIZER'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkAccent,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
