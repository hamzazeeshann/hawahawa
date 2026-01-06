import 'package:latlong2/latlong.dart' as osm;

class AppLatLng {
  final double latitude;
  final double longitude;

  const AppLatLng(this.latitude, this.longitude);

  osm.LatLng toOsm() => osm.LatLng(latitude, longitude);

  @override
  String toString() => '$latitude, $longitude';
}

class LocationResult {
  final double lat;
  final double lon;
  final String displayName;
  final String? timeZoneId;

  LocationResult({
    required this.lat,
    required this.lon,
    required this.displayName,
    this.timeZoneId,
  });

  factory LocationResult.fromNominatim(Map<String, dynamic> json) {
    return LocationResult(
      lat: double.parse(json['lat'].toString()),
      lon: double.parse(json['lon'].toString()),
      displayName: json['display_name'] ?? 'Unknown',
      timeZoneId: null,
    );
  }

  @override
  String toString() => '$displayName ($lat, $lon)';
}

class WeatherLocation {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double timezone;
  final bool isFavorite;

  const WeatherLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.isFavorite = false,
  });

  WeatherLocation copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    double? timezone,
    bool? isFavorite,
  }) {
    return WeatherLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezone: timezone ?? this.timezone,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
