import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Outcome of a single "Use my location" attempt.
sealed class LocationResult {
  const LocationResult();
}

class LocationSuccess extends LocationResult {
  const LocationSuccess(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

enum LocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unsupported,
  unknown,
}

class LocationError extends LocationResult {
  const LocationError(this.failure);

  final LocationFailure failure;
}

/// Thin wrapper around `geolocator` so screens stay testable.
///
/// The class is intentionally overridable: widget tests inject a fake
/// implementation and never touch a platform channel.
class LocationService {
  const LocationService();

  Future<LocationResult> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationError(LocationFailure.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationError(LocationFailure.permissionDenied);
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationError(LocationFailure.permissionDeniedForever);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationSuccess(position.latitude, position.longitude);
    } on TimeoutException {
      return const LocationError(LocationFailure.timeout);
    } on LocationServiceDisabledException {
      return const LocationError(LocationFailure.serviceDisabled);
    } on PermissionDeniedException {
      return const LocationError(LocationFailure.permissionDenied);
    } on UnsupportedError {
      return const LocationError(LocationFailure.unsupported);
    } catch (_) {
      return const LocationError(LocationFailure.unknown);
    }
  }
}
