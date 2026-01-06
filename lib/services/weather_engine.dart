abstract class WeatherEngine {
  Future<Map<String, dynamic>> fetchCurrentWeather(double lat, double lon);
  Future<List<Map<String, dynamic>>> getHourlyForecast(double lat, double lon);
  Future<List<Map<String, dynamic>>> getDailyForecast(double lat, double lon);
  Future<void> initialize();
}

class MockWeatherEngine implements WeatherEngine {
  @override
  Future<void> initialize() async {}

  @override
  Future<Map<String, dynamic>> fetchCurrentWeather(
    double lat,
    double lon,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'temperature': 24.5,
      'condition': 'Partly Cloudy',
      'weatherCode': 2,
      'humidity': 65,
      'windSpeed': 12.5,
      'windDirection': 180,
      'visibility': 10.0,
      'uvIndex': 5,
      'feelsLike': 23.8,
      'pressure': 1013,
      'cloudCover': 40,
      'dewPoint': 16.2,
      'sunriseTime': DateTime.now()
          .add(const Duration(hours: -2))
          .toIso8601String(),
      'sunsetTime': DateTime.now()
          .add(const Duration(hours: 6))
          .toIso8601String(),
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getHourlyForecast(
    double lat,
    double lon,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    return List.generate(24, (i) {
      final time = now.add(Duration(hours: i));
      return {
        'timestamp': time.toIso8601String(),
        'temperature': 20.0 + (i % 10),
        'condition': ['Sunny', 'Cloudy', 'Rainy', 'Windy', 'Clear'][i % 5],
        'weatherCode': i % 8,
        'humidity': 50 + (i % 40),
        'windSpeed': 5.0 + (i % 15),
        'precipitation': i % 5 == 0 ? (i % 3) * 2.0 : 0.0,
      };
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getDailyForecast(
    double lat,
    double lon,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final conditions = [
      'Sunny',
      'Cloudy',
      'Rainy',
      'Windy',
      'Clear',
      'Stormy',
      'Foggy',
    ];
    return List.generate(7, (i) {
      final date = now.add(Duration(days: i));
      return {
        'timestamp': date.toIso8601String(),
        'tempMax': 25.0 + (i % 8),
        'tempMin': 15.0 + (i % 8),
        'condition': conditions[i % 7],
        'weatherCode': i % 8,
        'precipitation': (i % 4) * 10.0,
        'windSpeed': 10.0 + (i % 12),
      };
    });
  }
}
