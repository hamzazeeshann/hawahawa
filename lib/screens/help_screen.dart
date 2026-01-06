import 'package:flutter/material.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/widgets/scene_panel.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: const Text('HELP & GUIDE'),
        backgroundColor: kDarkPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 200,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to Hawa Hawa',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your personal weather companion with real-time updates, '
                    'customizable backgrounds, and social features. '
                    'This guide will help you get started.',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.8),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 280,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Getting Started',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.location_on,
                    'Set Your Location',
                    'Use GPS, search by name, or select from the map. '
                        'Your location determines the weather data displayed.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.login,
                    'Create an Account (Optional)',
                    'Sign up to unlock social features like adding friends, '
                        'sharing locations, and saving custom presets online.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.settings,
                    'Customize Settings',
                    'Adjust temperature units, wind speed formats, time display, '
                        'and choose your preferred background mode.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 300,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Main Screen Controls',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.refresh,
                    'Refresh Weather',
                    'Tap the refresh icon to manually update weather data. '
                        'The app also refreshes automatically every minute.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.settings,
                    'Settings Menu',
                    'Access temperature, wind, distance, and time format settings. '
                        'Changes are saved automatically.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.palette,
                    'Customizer',
                    'Create custom weather backgrounds with adjustable parameters '
                        'like cloud density, rain intensity, and colors.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.person,
                    'Profile (Logged In)',
                    'View your profile, manage friends, and see pending friend requests. '
                        'Requires an account.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 250,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gesture Controls',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.swipe,
                    'Zen Mode (Swipe Right)',
                    'Swipe from left to right anywhere on the main screen '
                        'to enter Zen Mode - a minimalist view with only the background.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.touch_app,
                    'Exit Zen Mode',
                    'Tap anywhere or swipe from right to left to exit Zen Mode '
                        'and restore the full UI.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.arrow_upward,
                    'Forecast Menu',
                    'Drag the handle at the bottom upward to view hourly '
                        'and daily weather forecasts in detail.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 280,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unit Conversions',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.thermostat,
                    'Temperature',
                    'Choose between Celsius (°C) and Fahrenheit (°F). '
                        'Changes apply to current and forecast temperatures.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.air,
                    'Wind Speed',
                    'Select from meters per second (m/s), kilometers per hour (km/h), '
                        'or miles per hour (mph).',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.straighten,
                    'Distance/Visibility',
                    'Choose between kilometers (km) and miles (mi) '
                        'for visibility measurements.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 300,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Background Modes',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.wb_sunny,
                    'Realtime Weather',
                    'Dynamic background that changes based on your current location\'s '
                        'actual weather conditions.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.gradient,
                    'Custom Gradient',
                    'Use the customizer to create your own unique gradient background '
                        'with custom colors and effects.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.wallpaper,
                    'Static Gradient',
                    'A clean, fixed gradient background that doesn\'t change '
                        'with weather conditions.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 280,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Social Features',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.person_add,
                    'Add Friends',
                    'Search for users by username and send friend requests. '
                        'Connect with others to see their weather locations.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.notifications,
                    'Friend Requests',
                    'Accept or decline incoming friend requests from your profile. '
                        'A badge shows pending requests.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.cloud_upload,
                    'Share Presets',
                    'Save your custom weather backgrounds as presets and share them '
                        'with friends (feature requires account).',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 250,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Offline Mode',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.cloud_off,
                    'Cached Data',
                    'When offline, the app displays the last cached weather data. '
                        'An "Offline" badge appears in the top-left corner.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.sync,
                    'Auto-Sync',
                    'Weather data automatically syncs when you reconnect to the internet. '
                        'The offline badge disappears once updated.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 200,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Troubleshooting',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildHelpItem(
                    Icons.location_disabled,
                    'Location Issues',
                    'If GPS isn\'t working, check device permissions in Settings. '
                        'You can always search for a location manually.',
                  ),
                  const SizedBox(height: 12),
                  _buildHelpItem(
                    Icons.error_outline,
                    'Data Not Loading',
                    'Ensure you have an internet connection. Try manually refreshing. '
                        'Cached data will display if available.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ScenePanel(
            minWidth: double.infinity,
            minHeight: 150,
            showBorder: true,
            borderWidth: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tips & Tricks',
                    style: TextStyle(
                      color: kDarkText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Use Zen Mode for a clean weather wallpaper experience\n'
                    '• Save multiple favorite locations for quick switching\n'
                    '• Customize backgrounds to match your mood\n'
                    '• Enable 12-hour format for easier time reading\n'
                    '• Pull up the forecast menu to plan your day',
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.8),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: kDarkAccent, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: kDarkText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: kDarkText.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
