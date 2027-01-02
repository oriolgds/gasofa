/// Location service for handling device geolocation
library;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart'
    hide LocationServiceDisabledException;
import 'package:permission_handler/permission_handler.dart';

class LocationServiceDisabledException implements Exception {
  final String message;
  LocationServiceDisabledException([
    this.message = 'Location services are disabled.',
  ]);
  @override
  String toString() => message;
}

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _lastPosition;
  Position? get lastPosition => _lastPosition;

  /// Check and request location permissions
  Future<bool> requestPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Get current position
  Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      if (!await isLocationServiceEnabled()) {
        throw LocationServiceDisabledException();
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get position
      _lastPosition = await Geolocator.getCurrentPosition(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                accuracy: LocationAccuracy.high,
                timeLimit: Duration(seconds: 15),
                forceLocationManager: true,
              )
            : const LocationSettings(
                accuracy: LocationAccuracy.high,
                timeLimit: Duration(seconds: 15),
              ),
      );

      return _lastPosition;
    } on LocationServiceDisabledException {
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting location: $e');
      }
      return null;
    }
  }

  /// Get position stream to track location changes
  Stream<Position>? getPositionStream({int distanceFilter = 1000}) {
    try {
      return Geolocator.getPositionStream(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: distanceFilter,
                forceLocationManager: true,
              )
            : LocationSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: distanceFilter,
              ),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting location stream: $e');
      }

      // Check if it's the "disabled" error specifically
      if (e.toString().contains('disabled')) {
        throw LocationServiceDisabledException();
      }

      return null;
    }
  }

  /// Open app settings for location permission
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
