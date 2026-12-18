import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Where the student is, for the job list (browse-jobs minutes D3).
sealed class LocationResult {
  const LocationResult();
}

final class LocationFound extends LocationResult {
  const LocationFound(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

/// The student said no, or the phone's location is off. The app offers the area search.
final class LocationRefused extends LocationResult {
  const LocationRefused();
}

/// No location on this device or browser, or it took too long.
final class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

/// The phone's location, asked for with the system prompt (D3). Tests pass a fake.
abstract interface class LocationService {
  Future<LocationResult> current();
}

/// `geolocator` on Android, iOS and the web. Low accuracy is enough to list jobs within
/// kilometres, and it is all the app asks for (`ACCESS_COARSE_LOCATION` on Android).
class DeviceLocationService implements LocationService {
  const DeviceLocationService();

  @override
  Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationRefused();
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationRefused();
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationFound(position.latitude, position.longitude);
    } catch (e) {
      debugPrint('Location unavailable: $e');
      return const LocationUnavailable();
    }
  }
}
