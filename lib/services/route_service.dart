/// Route service using OSRM (Open Source Routing Machine, public instance).
///
/// Responsibilities:
/// 1. [getRoute] — fetch a driving route between two LatLng points from OSRM.
/// 2. [getStationsAlongRoute] — filter gas stations within [radiusKm] of the
///    route polyline, attaching the perpendicular distance as [extraDistanceKm].
/// 3. [getBestDetourStation] — pick the cheapest station among those along the
///    route (excluding the most expensive which acts as the "on-route" baseline).
library;

import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/user_discount.dart';
import '../models/discount_applier.dart';

// ─── Data models ─────────────────────────────────────────────────────────────

class RouteResult {
  /// Full decoded polyline from OSRM (GeoJSON coordinates).
  final List<LatLng> points;

  /// Total road distance in km.
  final double distanceKm;

  /// Estimated travel time in seconds.
  final int durationSeconds;

  const RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationSeconds,
  });

  /// Formatted duration string (e.g. "2h 15min").
  String get durationFormatted {
    final hours = durationSeconds ~/ 3600;
    final mins = (durationSeconds % 3600) ~/ 60;
    if (hours == 0) return '${mins}min';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}min';
  }
}

/// A station along the route with the extra detour distance attached.
class StationOnRoute {
  final GasStation station;

  /// Approx. km off the main route (perpendicular + approach distance).
  final double extraDistanceKm;

  /// Exact driving distance from origin to this station.
  final double distanceFromOriginKm;

  const StationOnRoute({
    required this.station,
    required this.extraDistanceKm,
    this.distanceFromOriginKm = 0.0,
  });
}

// ─── Service ─────────────────────────────────────────────────────────────────

class RouteService {
  static final RouteService _instance = RouteService._internal();
  factory RouteService() => _instance;
  RouteService._internal();

  static const _osrmBase = 'https://router.project-osrm.org';
  static const _timeout = Duration(seconds: 15);

  // Sampling: take a route point every ~500m to reduce O(N×M) cost.
  static const _sampleEveryMeters = 500.0;

  // ── 1. Route fetching ─────────────────────────────────────────────────────

  /// Fetches a driving route from [origin] to [destination].
  /// Returns [null] on timeout or API error.
  Future<RouteResult?> getRoute(LatLng origin, LatLng destination) async {
    final url = Uri.parse(
      '$_osrmBase/route/v1/driving/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    try {
      if (kDebugMode) debugPrint('[RouteService] Fetching route → $url');

      final response = await http.get(url).timeout(_timeout);

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint('[RouteService] HTTP ${response.statusCode}');
        }
        return null;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final code = data['code'] as String? ?? '';
      if (code != 'Ok') {
        if (kDebugMode) debugPrint('[RouteService] OSRM code: $code');
        return null;
      }

      final routes = data['routes'] as List<dynamic>;
      if (routes.isEmpty) return null;

      final route = routes[0] as Map<String, dynamic>;
      final distanceM = (route['distance'] as num).toDouble();
      final durationS = (route['duration'] as num).toInt();

      final geometry = route['geometry'] as Map<String, dynamic>;
      final coords = geometry['coordinates'] as List<dynamic>;

      final points = coords.map((c) {
        final pair = c as List<dynamic>;
        return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
      }).toList();

      if (kDebugMode) {
        debugPrint(
          '[RouteService] Route: ${(distanceM / 1000).toStringAsFixed(1)} km, '
          '${points.length} points',
        );
      }

      return RouteResult(
        points: points,
        distanceKm: distanceM / 1000,
        durationSeconds: durationS,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[RouteService] Error: $e');
      return null;
    }
  }

  // ── 2. Stations along route ───────────────────────────────────────────────

  /// Returns stations within [radiusKm] of the route polyline.
  ///
  /// Uses a decimated sample of route points (every [_sampleEveryMeters]) to
  /// keep the computation tractable for long routes.
  List<StationOnRoute> getStationsAlongRoute({
    required List<GasStation> stations,
    required List<LatLng> routePoints,
    required double radiusKm,
    required FuelType fuelType,
    List<UserDiscount> userDiscounts = const [],
  }) {
    if (routePoints.isEmpty || stations.isEmpty) return [];

    // Decimate route points to one every ~500m
    final samples = _decimatePoints(routePoints, _sampleEveryMeters);

    final List<double> accumDists = List<double>.filled(samples.length, 0.0);
    for (int i = 1; i < samples.length; i++) {
      accumDists[i] =
          accumDists[i - 1] +
          _haversineKm(
            samples[i - 1].latitude,
            samples[i - 1].longitude,
            samples[i].latitude,
            samples[i].longitude,
          );
    }

    final result = <StationOnRoute>[];

    for (final station in stations) {
      if (!station.hasPrice(fuelType)) continue;
      if (!station.latitude.isFinite || !station.longitude.isFinite) continue;

      double minDist = double.infinity;
      int closestIdx = 0;
      for (int i = 0; i < samples.length; i++) {
        final pt = samples[i];
        final d = _haversineKm(
          station.latitude,
          station.longitude,
          pt.latitude,
          pt.longitude,
        );
        if (d < minDist) {
          minDist = d;
          closestIdx = i;
        }
      }

      if (minDist <= radiusKm) {
        result.add(
          StationOnRoute(
            station: station,
            extraDistanceKm: minDist,
            distanceFromOriginKm: accumDists[closestIdx],
          ),
        );
      }
    }

    // Sort by price ascending (cheapest first)
    result.sort((a, b) {
      final pa =
          DiscountApplier.applyDiscounts(
            a.station,
            a.station.getPrice(fuelType),
            userDiscounts,
          ) ??
          a.station.getPrice(fuelType)!;
      final pb =
          DiscountApplier.applyDiscounts(
            b.station,
            b.station.getPrice(fuelType),
            userDiscounts,
          ) ??
          b.station.getPrice(fuelType)!;
      return pa.compareTo(pb);
    });

    if (kDebugMode) {
      debugPrint(
        '[RouteService] ${result.length} stations within ${radiusKm}km of route',
      );
    }

    return result;
  }

  /// Fetches exact driving distances from origin to top candidate stations using OSRM table service.
  /// Spatially distributes candidates along the route to prevent geographic clustering near cheap borders.
  Future<List<StationOnRoute>> enrichWithAccurateDistances(
    LatLng origin,
    List<StationOnRoute> stations, {
    int limit = 45,
  }) async {
    if (stations.isEmpty) return [];

    // 1. Sort stations by distance from origin to process them sequentially
    final sortedByDist = List<StationOnRoute>.from(stations);
    sortedByDist.sort(
      (a, b) => a.distanceFromOriginKm.compareTo(b.distanceFromOriginKm),
    );

    final double maxDist = sortedByDist.last.distanceFromOriginKm;

    // 2. Divide the route into 80 km intervals to guarantee candidate representation along the whole trip
    final double intervalSize = 80.0;
    final int numIntervals = (maxDist / intervalSize).ceil();

    final Set<String> selectedIds = {};
    final List<StationOnRoute> distributedCandidates = [];

    // Create a lookup rank for prices using the original list order (which is sorted by price ascending)
    final Map<String, int> priceRank = {
      for (int idx = 0; idx < stations.length; idx++)
        stations[idx].station.id: idx,
    };

    for (int i = 0; i < numIntervals; i++) {
      final double start = i * intervalSize;
      final double end = (i + 1) * intervalSize;

      final intervalStations = sortedByDist
          .where(
            (s) =>
                s.distanceFromOriginKm >= start && s.distanceFromOriginKm < end,
          )
          .toList();

      if (intervalStations.isEmpty) continue;

      // Sort by price ascending using price rank
      intervalStations.sort((a, b) {
        final ra = priceRank[a.station.id] ?? 999999;
        final rb = priceRank[b.station.id] ?? 999999;
        return ra.compareTo(rb);
      });

      // Select top 2 cheapest stations in this interval
      for (final s in intervalStations.take(2)) {
        if (!selectedIds.contains(s.station.id)) {
          selectedIds.add(s.station.id);
          distributedCandidates.add(s);
        }
      }
    }

    // 3. Also include the top 10 cheapest stations overall
    for (final s in stations.take(10)) {
      if (!selectedIds.contains(s.station.id)) {
        selectedIds.add(s.station.id);
        distributedCandidates.add(s);
      }
    }

    // Limit to avoid OSRM overload (45 fit in a single OSRM coordinate matrix request)
    final candidates = distributedCandidates.take(limit).toList();
    if (candidates.isEmpty) return [];

    // Max 100 coordinates per request on public OSRM. We use chunks of 50.
    for (int i = 0; i < candidates.length; i += 50) {
      final chunk = candidates.sublist(i, min(i + 50, candidates.length));
      final coords =
          '${origin.longitude},${origin.latitude};${chunk.map((s) => '${s.station.longitude},${s.station.latitude}').join(';')}';

      final url = Uri.parse(
        '$_osrmBase/table/v1/driving/$coords?sources=0&annotations=distance',
      );

      try {
        final response = await http.get(url).timeout(_timeout);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final distances = data['distances'][0] as List<dynamic>;
          for (int j = 0; j < chunk.length; j++) {
            final distMeters = (distances[j + 1] as num?)?.toDouble() ?? 0.0;
            candidates[i + j] = StationOnRoute(
              station: chunk[j].station,
              extraDistanceKm: chunk[j].extraDistanceKm,
              distanceFromOriginKm: distMeters / 1000,
            );
          }
        } else {
          _fallbackLinearDistances(origin, candidates, i, chunk);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('[RouteService] OSRM Table Error: $e');
        _fallbackLinearDistances(origin, candidates, i, chunk);
      }
    }
    return candidates;
  }

  void _fallbackLinearDistances(
    LatLng origin,
    List<StationOnRoute> candidates,
    int startIdx,
    List<StationOnRoute> chunk,
  ) {
    for (int j = 0; j < chunk.length; j++) {
      final distKm = _haversineKm(
        origin.latitude,
        origin.longitude,
        chunk[j].station.latitude,
        chunk[j].station.longitude,
      );
      // Rough approximation (multiply by 1.2 for road curvature)
      candidates[startIdx + j] = StationOnRoute(
        station: chunk[j].station,
        extraDistanceKm: chunk[j].extraDistanceKm,
        distanceFromOriginKm: distKm * 1.2,
      );
    }
  }

  // ── 3. Best detour station ────────────────────────────────────────────────

  /// Returns the [bestDetour] (cheapest) and [onRoute] (most expensive)
  /// stations for the copilot analysis.
  ///
  /// Returns null if fewer than 2 stations are available.
  ({StationOnRoute detour, StationOnRoute onRoute})? getBestDetourPair(
    List<StationOnRoute> stationsOnRoute,
  ) {
    if (stationsOnRoute.length < 2) return null;
    // Already sorted ascending — cheapest first, most expensive last
    return (detour: stationsOnRoute.first, onRoute: stationsOnRoute.last);
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Decimates [points] keeping one point every [everyMeters].
  List<LatLng> _decimatePoints(List<LatLng> points, double everyMeters) {
    if (points.length <= 2) return points;
    final sample = <LatLng>[points.first];
    double accumulated = 0.0;
    for (int i = 1; i < points.length; i++) {
      accumulated +=
          _haversineKm(
            points[i - 1].latitude,
            points[i - 1].longitude,
            points[i].latitude,
            points[i].longitude,
          ) *
          1000;
      if (accumulated >= everyMeters) {
        sample.add(points[i]);
        accumulated = 0.0;
      }
    }
    sample.add(points.last);
    return sample;
  }

  static double _haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * pi / 180.0;
}
