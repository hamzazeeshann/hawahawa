import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/models/weather_model.dart';
import 'package:hawahawa/models/settings_model.dart';
import 'package:hawahawa/providers/weather_provider.dart';
import 'package:hawahawa/providers/settings_provider.dart';
import 'package:hawahawa/providers/location_provider.dart';
import 'package:hawahawa/widgets/safe_zone_container.dart';
import 'package:hawahawa/widgets/background_engine.dart';
import 'package:hawahawa/screens/settings_screen.dart';
import 'package:hawahawa/screens/customizer_screen.dart';
import 'package:hawahawa/screens/help_screen.dart';
import 'package:hawahawa/screens/pullup_forecast_menu.dart';
import 'package:hawahawa/screens/profile_screen.dart';
import 'package:hawahawa/screens/user_search_screen.dart';
import 'package:hawahawa/screens/friends_presets_screen.dart';
import 'package:hawahawa/providers/auth_provider.dart';

final zenModeProvider = StateProvider<bool>((ref) => false);

class WeatherDisplayScreen extends ConsumerStatefulWidget {
  const WeatherDisplayScreen({super.key});

  @override
  ConsumerState<WeatherDisplayScreen> createState() =>
      _WeatherDisplayScreenState();
}

class _WeatherDisplayScreenState extends ConsumerState<WeatherDisplayScreen> {
  late Timer _timer;
  late Timer _refreshTimer;
  bool _isRefreshing = false;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _refreshWeather();
    });
  }

  Future<void> _loadInitialWeather() async {
    if (_hasInitialized) return;
    _hasInitialized = true;

    final location = ref.read(locationProvider);
    if (location != null) {
      try {
        await ref
            .read(weatherProvider.notifier)
            .fetchWeather(location.lat, location.lon, location.displayName);
      } catch (e) {
        debugPrint('Initial weather load error: $e');
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _refreshTimer.cancel();
    super.dispose();
  }

  Future<void> _refreshWeather() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);

    try {
      final location = ref.read(locationProvider);
      if (location != null) {
        await ref
            .read(weatherProvider.notifier)
            .fetchWeather(location.lat, location.lon, location.displayName);
      }
    } catch (e) {
      debugPrint('Refresh error: $e');
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  String _formatTemp(num? temp, int unit) {
    if (temp == null) return 'N/A';
    final converted = unit == 0 ? temp : (temp * 9 / 5) + 32;
    final unitSymbol = unit == 0 ? '°C' : '°F';
    return '${converted.toStringAsFixed(0)}$unitSymbol';
  }

  String _formatWind(num? wind, int unit) {
    if (wind == null) return 'N/A';
    double converted;
    String unitSymbol;
    switch (unit) {
      case 1:
        converted = wind * 3.6;
        unitSymbol = 'km/h';
        break;
      case 2:
        converted = wind * 2.237;
        unitSymbol = 'mph';
        break;
      default:
        converted = wind.toDouble();
        unitSymbol = 'm/s';
    }
    return '${converted.toStringAsFixed(1)} $unitSymbol';
  }

  String _formatDistance(num? dist, int unit) {
    if (dist == null) return 'N/A';
    final converted = unit == 0 ? dist / 1000 : dist / 1609.34;
    final unitSymbol = unit == 0 ? 'km' : 'mi';
    return '${converted.toStringAsFixed(1)} $unitSymbol';
  }

  @override
  Widget build(BuildContext context) {
    final weather = ref.watch(weatherProvider);
    final settings = ref.watch(settingsProvider);
    final zenMode = ref.watch(zenModeProvider);
    final location = ref.watch(locationProvider);

    // Trigger initial weather load when location becomes available
    if (location != null && !_hasInitialized) {
      Future.microtask(() => _loadInitialWeather());
    }

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! > 0) {
            ref.read(zenModeProvider.notifier).state = true;
          } else if (details.primaryVelocity! < 0) {
            ref.read(zenModeProvider.notifier).state = false;
          }
        }
      },
      onTap: () {
        if (zenMode) {
          ref.read(zenModeProvider.notifier).state = false;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeZoneContainer(
          child: Stack(
            children: [
              const BackgroundEngine(),
              if (!zenMode && weather != null)
                Positioned.fill(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 80,
                      ),
                      child: _buildWeatherContent(weather, settings),
                    ),
                  ),
                ),
              if (!zenMode && weather == null)
                const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: kDarkAccent),
                      SizedBox(height: 16),
                      Text(
                        'Loading weather...',
                        style: TextStyle(color: kDarkText, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              if (!zenMode)
                Positioned(
                  top: 50,
                  left: 0,
                  right: 0,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildIconButton(
                          _isRefreshing ? Icons.hourglass_bottom : Icons.refresh,
                          _isRefreshing ? null : _refreshWeather,
                        ),
                        const SizedBox(width: 6),
                        _buildIconButton(
                          Icons.person_search,
                        () {
                          final authState = ref.read(authProvider);
                          if (authState.isAuthenticated) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UserSearchScreen(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please login to search users')),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.person,
                        () {
                          final authState = ref.read(authProvider);
                          if (authState.isAuthenticated) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please login to view profile')),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.cloud_queue,
                        () {
                          final authState = ref.read(authProvider);
                          if (authState.isAuthenticated) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const FriendsPresetsScreen(),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please login to view presets')),
                            );
                          }
                        },
                      ),
                      const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.settings,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.palette,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CustomizerScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildIconButton(
                        Icons.help_outline,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HelpScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!zenMode) const PullUpForecastMenu(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherContent(WeatherReport report, AppSettings settings) {
    final current = report.current;
    if (current == null) {
      return const Text('No data', style: TextStyle(color: kDarkText));
    }

    final temp = current.values['temperature'] as num?;
    final condition = current.values['weatherCode'];
    final humidity = current.values['humidity'] as num?;
    final windSpeed = current.values['windSpeed'] as num?;
    final visibility = current.values['visibility'] as num?;
    final uvIndex = current.values['uvIndex'] as num?;

    final timeStr = current.getFormattedTime(
      timezoneOffset: report.timezoneOffset,
      is24HourFormat: settings.timeFormat == 0,
    );

    final dateStr = DateFormat('EEEE, MMM d').format(DateTime.now());

    return Column(
      children: [
        Text(
          _getShortName(report.locationName),
          style: const TextStyle(
            color: kDarkText,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          timeStr,
          style: TextStyle(
            color: kDarkText.withValues(alpha: 0.8),
            fontSize: 18,
          ),
        ),
        Text(
          dateStr,
          style: TextStyle(
            color: kDarkText.withValues(alpha: 0.7),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: kGlassDark.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Text(
                    _formatTemp(temp, settings.tempUnit),
                    style: const TextStyle(
                      color: kDarkText,
                      fontSize: 96,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.formatValue('weatherCode', condition),
                    style: TextStyle(
                      color: kDarkText.withValues(alpha: 0.85),
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildMetric(
              'Humidity',
              '${humidity?.toStringAsFixed(0) ?? 'N/A'}%',
            ),
            _buildMetric(
              'Wind',
              _formatWind(windSpeed, settings.windSpeedUnit),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildMetric(
              'Visibility',
              _formatDistance(visibility, settings.distanceUnit),
            ),
            _buildMetric('UV Index', uvIndex?.toStringAsFixed(1) ?? 'N/A'),
          ],
        ),
      ],
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: kDarkText.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: kDarkText,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback? onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: kGlassDark.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kDarkAccent.withValues(alpha: 0.3)),
      ),
      child: IconButton(
        icon: Icon(icon, color: onPressed != null ? kDarkText : Colors.grey),
        onPressed: onPressed,
        iconSize: 16,
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 32,
        ),
      ),
    );
  }

  String _getShortName(String? name) {
    if (name == null || name.isEmpty) return 'Unknown';
    final parts = name.split(',');
    String short = parts[0].trim();
    if (short.length > 20) {
      short = short.split(' ')[0];
    }
    return short;
  }
}
