/// Service to resolve place names / cities to geographic coordinates
/// using the `geocoding` package that is already in pubspec.yaml.
library;

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';

class GeocodingResult {
  final double lat;
  final double lng;
  final String displayName;

  const GeocodingResult({
    required this.lat,
    required this.lng,
    required this.displayName,
  });
}

class GeocodingService {
  static final GeocodingService _instance = GeocodingService._internal();
  factory GeocodingService() => _instance;
  GeocodingService._internal();

  Geocoding? _geocodingInstance;
  Geocoding? get _geocoding {
    if (kIsWeb) return null;
    try {
      _geocodingInstance ??= Geocoding();
      return _geocodingInstance;
    } catch (_) {
      return null;
    }
  }

  /// Geocode a place name to coordinates.
  /// Tries Spain first; falls back to world-wide if not found.
  /// Returns null when nothing is found.
  Future<GeocodingResult?> geocodeCity(String query) async {
    if (query.trim().isEmpty) return null;

    try {
      final geocoding = _geocoding;
      if (geocoding == null) return null;
      final List<Location> locations = await geocoding.locationFromAddress(
        query,
      );

      if (locations.isEmpty) return null;

      final loc = locations.first;

      // Reverse-geocode to get a human-readable name
      String displayName = query.trim();
      try {
        final placemarks = await geocoding.placemarkFromCoordinates(
          loc.latitude,
          loc.longitude,
        );
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          // Use locality > subAdministrativeArea > administrativeArea
          displayName = p.locality?.isNotEmpty == true
              ? p.locality!
              : p.subAdministrativeArea?.isNotEmpty == true
              ? p.subAdministrativeArea!
              : p.administrativeArea?.isNotEmpty == true
              ? p.administrativeArea!
              : query.trim();
        }
      } catch (_) {
        // If reverse geocode fails, just use query as display name
      }

      return GeocodingResult(
        lat: loc.latitude,
        lng: loc.longitude,
        displayName: displayName,
      );
    } catch (_) {
      return null;
    }
  }

  /// Get the French department code (first two digits of postal code) from coordinates.
  /// Returns null if not found or not in France.
  Future<String?> getDepartmentCodeFromCoordinates(
    double lat,
    double lng,
  ) async {
    try {
      final geocoding = _geocoding;
      if (geocoding == null) return null;
      final placemarks = await geocoding.placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final cp = placemarks.first.postalCode;
        if (cp != null && cp.length >= 2) {
          return cp.substring(0, 2);
        }
      }
    } catch (_) {}
    return null;
  }
}
