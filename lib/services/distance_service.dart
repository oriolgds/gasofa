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
  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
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

  /// Calculate distances for a list of gas stations from a given position (async via Isolate)
  Future<void> calculateDistances(
    List<GasStation> stations,
    double userLat,
    double userLon,
  ) async {
    if (stations.isEmpty) return;

    // We can't easily mutate the objects inside the isolate and have it reflect in main isolate.
    // Instead, we compute a map of ID -> Distance and apply it in the main isolate.
    final result = await compute(_calculateWorker, {
      'stations': stations.map((s) => {'id': s.id, 'lat': s.latitude, 'lng': s.longitude}).toList(),
      'userLat': userLat,
      'userLon': userLon,
    });

    for (var station in stations) {
      if (result.containsKey(station.id)) {
        station.distanceKm = result[station.id];
      }
    }
  }

  static Map<String, double> _calculateWorker(Map<String, dynamic> args) {
    final stations = args['stations'] as List<dynamic>;
    final userLat = args['userLat'] as double;
    final userLon = args['userLon'] as double;

    final map = <String, double>{};
    for (var s in stations) {
      final id = s['id'] as String;
      final lat = s['lat'] as double;
      final lng = s['lng'] as double;
      map[id] = calculateDistance(userLat, userLon, lat, lng);
    }
    return map;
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
