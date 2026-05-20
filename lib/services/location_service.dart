import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../core/constants.dart';
import '../core/exceptions.dart';

/// Simple latitude/longitude value object.
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  @override
  String toString() => 'LatLng($latitude, $longitude)';
}

/// Provides the device's current GPS coordinates.
///
/// Requirement 4.4: If GPS coordinates cannot be obtained within
/// [kLocationTimeoutSeconds] seconds, [LocationTimeoutException] is thrown.
class LocationService {
  /// Returns the device's current GPS position.
  ///
  /// Steps:
  /// 1. Checks whether location services are enabled on the device.
  /// 2. Checks / requests location permission.
  /// 3. Calls [Geolocator.getCurrentPosition] with a [kLocationTimeoutSeconds]
  ///    second timeout.
  ///
  /// Throws [LocationTimeoutException] when:
  /// - Location services are disabled.
  /// - Permission is denied or permanently denied.
  /// - The GPS fix is not obtained within [kLocationTimeoutSeconds] seconds.
  Future<LatLng> getCurrentLocation() async {
    // 1. Verify that location services are enabled.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationTimeoutException();
    }

    // 2. Check current permission status.
    LocationPermission permission = await Geolocator.checkPermission();

    // 3. Request permission if not yet granted.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationTimeoutException();
      }
    }

    // 4. Permanently denied — cannot request again.
    if (permission == LocationPermission.deniedForever) {
      throw const LocationTimeoutException();
    }

    // 5. Obtain position with a hard timeout.
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(
        Duration(seconds: kLocationTimeoutSeconds),
      );

      return LatLng(position.latitude, position.longitude);
    } on TimeoutException {
      throw const LocationTimeoutException();
    }
  }
}
