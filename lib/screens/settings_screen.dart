import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/providers/settings_provider.dart';
import 'package:hawahawa/providers/location_provider.dart';
import 'package:hawahawa/widgets/scene_panel.dart';
import 'package:hawahawa/screens/map_picker_screen.dart';
import 'package:hawahawa/screens/search_location_screen.dart';
import 'package:hawahawa/screens/splash_screen.dart';
import 'package:hawahawa/main.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _resetApp(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: kDarkSecondary,
        title: const Text('Reset App?', style: TextStyle(color: kDarkText)),
        content: const Text(
          'This will clear ALL data including:\n\n'
          '• Your saved location\n'
          '• All settings\n'
          '• Authentication (will be logged out)\n'
          '• Cached weather data\n'
          '• Custom presets\n\n'
          'The app will restart from the beginning.',
          style: TextStyle(color: kDarkText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: kDarkText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.withValues(alpha: 0.2),
            ),
            child: const Text(
              'Reset Everything',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (context.mounted) {
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (c) => const SplashScreen(reset: true),
            ),
            (Route<dynamic> route) => false,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('App reset successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Reset error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final location = ref.watch(locationProvider);

    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        backgroundColor: kDarkPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (location != null)
            ScenePanel(
              minWidth: double.infinity,
              minHeight: 80,
              showBorder: true,
              borderWidth: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: kDarkAccent),
                        const SizedBox(width: 12),
                        const Text(
                          'Current Location:',
                          style: TextStyle(
                            color: kDarkText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      location.displayName,
                      style: TextStyle(
                        color: kDarkText.withValues(alpha: 0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 120,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Temperature Unit',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'Celsius (°C)',
                          settings.tempUnit == 0,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setTempUnit(0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'Fahrenheit (°F)',
                          settings.tempUnit == 1,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setTempUnit(1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 120,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Wind Speed Unit',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'm/s',
                          settings.windSpeedUnit == 0,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setWindSpeedUnit(0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'km/h',
                          settings.windSpeedUnit == 1,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setWindSpeedUnit(1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'mph',
                          settings.windSpeedUnit == 2,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setWindSpeedUnit(2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 120,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Distance Unit',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'Kilometers',
                          settings.distanceUnit == 0,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setDistanceUnit(0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          'Miles',
                          settings.distanceUnit == 1,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setDistanceUnit(1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 120,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Time Format',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          '24 Hour',
                          settings.timeFormat == 0,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setTimeFormat(0),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildOptionButton(
                          context,
                          '12 Hour (AM/PM)',
                          settings.timeFormat == 1,
                          () => ref
                              .read(settingsProvider.notifier)
                              .setTimeFormat(1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 120,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Background Mode',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionButton(
                    context,
                    'Realtime Weather',
                    settings.backgroundMode == 0,
                    () => ref
                        .read(settingsProvider.notifier)
                        .setBackgroundMode(0),
                  ),
                  const SizedBox(height: 8),
                  _buildOptionButton(
                    context,
                    'Custom Gradient',
                    settings.backgroundMode == 1,
                    () => ref
                        .read(settingsProvider.notifier)
                        .setBackgroundMode(1),
                  ),
                  const SizedBox(height: 8),
                  _buildOptionButton(
                    context,
                    'Static Gradient',
                    settings.backgroundMode == 2,
                    () => ref
                        .read(settingsProvider.notifier)
                        .setBackgroundMode(2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'LOCATION MANAGEMENT',
            style: TextStyle(
              color: kDarkAccent,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 140,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final location = await ref
                          .read(locationProvider.notifier)
                          .requestGpsLocation();
                      if (location != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Location updated: ${location.displayName}',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.location_on),
                    label: const Text('Use GPS Location'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkAccent,
                      foregroundColor: kDarkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final location = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MapPickerScreen(),
                        ),
                      );
                      if (location != null && context.mounted) {
                        ref
                            .read(locationProvider.notifier)
                            .setLocation(location);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Location updated: ${location.displayName}',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('Select from Map'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkAccent,
                      foregroundColor: kDarkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final location = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SearchLocationScreen(),
                        ),
                      );
                      if (location != null && context.mounted) {
                        ref
                            .read(locationProvider.notifier)
                            .setLocation(location);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Location updated: ${location.displayName}',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Search Location'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDarkAccent,
                      foregroundColor: kDarkText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'DANGER ZONE',
            style: TextStyle(
              color: Colors.red,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 80,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _resetApp(context, ref),
                icon: const Icon(Icons.restore),
                label: const Text('RESET APP (Clear All Data)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withValues(alpha: 0.3),
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: selected
              ? kDarkAccent.withValues(alpha: 0.3)
              : kDarkSecondary.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? kDarkAccent : kDarkAccent.withValues(alpha: 0.2),
            width: selected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? kDarkText : kDarkText.withValues(alpha: 0.7),
              fontSize: 14,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}