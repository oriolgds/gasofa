/// Location service for handling device geolocation
library;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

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
        return null;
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

      // Try to get a fast cached position first
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        // You could check if it's recent enough here, but for responsiveness,
        // using the last known position immediately is best for pull-to-refresh
        _lastPosition = lastKnown;
        return _lastPosition;
      }

      // Fallback to getting current position if no cached position exists
      _lastPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5), // Reduced to 5 seconds for snappier UI
        ),
      );

      return _lastPosition;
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
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distanceFilter, // Trigger update only when moving > 1000m
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error getting location stream: $e');
      }
      return null;
    }
  }

  /// Open app settings for location permission
  Future<void> openLocationSettings() async {
    await openAppSettings();
  }
}
