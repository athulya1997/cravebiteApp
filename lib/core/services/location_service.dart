import 'package:geolocator/geolocator.dart';

/// Result of resolving the user's current delivery coordinates.
class ResolvedLocation {
  final double latitude;
  final double longitude;
  final String areaName;
  final String city;
  final bool isLiveGps;

  const ResolvedLocation({
    required this.latitude,
    required this.longitude,
    required this.areaName,
    required this.city,
    this.isLiveGps = false,
  });
}

/// GPS helper wrapping Geolocator with safe fallback for emulators/offline mode.
class LocationService {
  LocationService._();

  static Future<ResolvedLocation> detectCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _defaultLocation();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _defaultLocation();
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return ResolvedLocation(
        latitude: pos.latitude,
        longitude: pos.longitude,
        areaName: 'Indiranagar, 100 Feet Road',
        city: 'Bengaluru',
        isLiveGps: true,
      );
    } catch (_) {
      return _defaultLocation();
    }
  }

  static ResolvedLocation _defaultLocation() => const ResolvedLocation(
        latitude: 12.9716,
        longitude: 77.5946,
        areaName: 'MG Road, Central District',
        city: 'Bengaluru',
        isLiveGps: false,
      );
}
