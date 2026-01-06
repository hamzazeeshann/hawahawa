import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hawahawa/models/location_model.dart';

class LocationService {
  static Future<bool> requestLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final result = await Geolocator.requestPermission();
      return result == LocationPermission.whileInUse ||
          result == LocationPermission.always;
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static Future<AppLatLng?> getCurrentLocation() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) return null;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return AppLatLng(position.latitude, position.longitude);
    } catch (e) {
      return null;
    }
  }

  static Future<String?> getLocationName(
    double latitude,
    double longitude,
  ) async {
    try {
      final addresses = await placemarkFromCoordinates(latitude, longitude);
      if (addresses.isNotEmpty) {
        final address = addresses.first;
        return '${address.locality ?? address.administrativeArea}, ${address.country}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<LocationResult?> searchLocation(String query) async {
    try {
      final locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        final location = locations.first;
        final displayName =
            await _getDisplayName(location.latitude, location.longitude) ??
            query;
        return LocationResult(
          lat: location.latitude,
          lon: location.longitude,
          displayName: displayName,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<String?> _getDisplayName(double lat, double lon) async {
    try {
      final addresses = await placemarkFromCoordinates(lat, lon);
      if (addresses.isNotEmpty) {
        final address = addresses.first;
        return '${address.locality ?? address.administrativeArea}, ${address.country}';
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<double> getTimezoneOffset(
    double latitude,
    double longitude,
  ) async {
    return 0;
  }
}
