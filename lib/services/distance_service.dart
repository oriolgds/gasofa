/// Distance service for calculating distances between locations
library;

import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/gas_station.dart';

class DistanceService {
  static final DistanceService _instance = DistanceService._internal();
  factory DistanceService() => _instance;
  DistanceService._internal();

  /// Calculate distance between two coordinates in kilometers using Haversine formula
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _toRad(double deg) => deg * pi / 180.0;

  /// Calculate distances for a list of gas stations from a given position with chunking
  Future<void> calculateDistances(
    List<GasStation> stations,
    double userLat,
    double userLon,
  ) async {
    if (stations.isEmpty) return;

    const int chunkSize = 1000;
    for (int i = 0; i < stations.length; i += chunkSize) {
      final end = (i + chunkSize < stations.length)
          ? i + chunkSize
          : stations.length;
      for (int j = i; j < end; j++) {
        final station = stations[j];
        station.distanceKm = calculateDistance(
          userLat,
          userLon,
          station.latitude,
          station.longitude,
        );
      }
      // Yield to event loop to keep UI smooth
      await Future.delayed(Duration.zero);
    }
  }

  /// Sort stations by distance (closest first)
  void sortByDistance(List<GasStation> stations) {
    stations.sort((a, b) {
      if (a.distanceKm == null && b.distanceKm == null) return 0;
      if (a.distanceKm == null) return 1;
      if (b.distanceKm == null) return -1;
      return a.distanceKm!.compareTo(b.distanceKm!);
    });
  }
}
