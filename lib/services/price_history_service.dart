/// Service to fetch historical fuel prices from the Lambda API,
/// with Isar-backed local caching.
///
/// Cache strategy:
/// - Short intervals (week1, month1, month3) → refresh after 24h
/// - Long intervals  (month9, year1, year2, year5) → refresh after 7 days
///
/// Historical data is immutable (past prices never change), so cached
/// data for long intervals is almost never invalidated. Only the most
/// recent days in short intervals need periodic re-fetching.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/historical_price_entry.dart';
import '../models/history_cache_entity.dart';
import 'database_service.dart';

class PriceHistoryService {
  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;
  PriceHistoryService._internal();

  final DatabaseService _db = DatabaseService();

  // ── Cache TTLs ─────────────────────────────────────────────────────────────

  /// Short intervals: refresh after 24h (new days may have appeared).
  static const _shortIntervals = {'week1', 'month1', 'month3'};
  static const _shortTtl = Duration(hours: 24);

  /// Long intervals: refresh after 7 days (almost all data is historical).
  static const _longTtl = Duration(days: 7);

  // ── API ────────────────────────────────────────────────────────────────────

  String get _apiBaseUrl {
    final url = dotenv.env['AWS_API_URL'] ?? '';
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Returns historical prices for [stationId] at the given [interval].
  ///
  /// Serves from Isar cache if the entry is still fresh. Otherwise,
  /// fetches from the Lambda API and stores the result in Isar.
  Future<List<HistoricalPriceEntry>> getHistory(
    String stationId,
    String interval,
  ) async {
    if (stationId.isEmpty) return [];

    // 1. Check Isar cache
    final cached = await _db.getHistoryCache(stationId, interval);
    if (cached != null && _isFresh(cached, interval)) {
      if (kDebugMode) {
        print('[PriceHistoryService] Cache hit for $stationId/$interval '
            '(cached ${_age(cached.cachedAt)} ago)');
      }
      return _decode(cached.itemsJson);
    }

    // 2. Fetch from Lambda API
    if (kDebugMode) {
      print('[PriceHistoryService] Fetching $stationId/$interval from API...');
    }
    final entries = await _fetchFromApi(stationId, interval);

    // 3. Cache result in Isar (even on empty response, to avoid hammering the API)
    if (entries.isNotEmpty) {
      await _db.saveHistoryCache(
        HistoryCacheEntity()
          ..cacheKey = '${stationId}_$interval'
          ..stationId = stationId
          ..interval = interval
          ..cachedAt = DateTime.now()
          ..itemsJson = _encode(entries),
      );
    }

    return entries;
  }

  /// Force-refresh the cache for a station (e.g., pull-to-refresh).
  Future<List<HistoricalPriceEntry>> refreshHistory(
    String stationId,
    String interval,
  ) async {
    await _db.clearHistoryCache(stationId);
    return getHistory(stationId, interval);
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  bool _isFresh(HistoryCacheEntity cached, String interval) {
    final ttl = _shortIntervals.contains(interval) ? _shortTtl : _longTtl;
    return DateTime.now().difference(cached.cachedAt) < ttl;
  }

  String _age(DateTime cachedAt) {
    final diff = DateTime.now().difference(cachedAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  Future<List<HistoricalPriceEntry>> _fetchFromApi(
    String stationId,
    String interval,
  ) async {
    final uri = Uri.parse(
      '$_apiBaseUrl?stationId=$stationId&interval=$interval',
    );
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        if (kDebugMode) {
          print('[PriceHistoryService] HTTP ${response.statusCode} → $uri');
        }
        return [];
      }
      final body = json.decode(response.body) as Map<String, dynamic>;
      final items = body['items'] as List<dynamic>? ?? [];
      return items
          .map((e) => HistoricalPriceEntry.fromJson(e as Map<String, dynamic>))
          .where((e) => !e.isEmpty)
          .toList();
    } catch (e) {
      if (kDebugMode) print('[PriceHistoryService] Error: $e');
      return [];
    }
  }

  /// Encode entries to JSON string for Isar storage.
  String _encode(List<HistoricalPriceEntry> entries) {
    return json.encode(entries.map((e) {
      final m = <String, dynamic>{'date': e.date.toIso8601String().split('T')[0]};
      if (e.g95 != null) m['g95'] = e.g95;
      if (e.g98 != null) m['g98'] = e.g98;
      if (e.diesel != null) m['diesel'] = e.diesel;
      if (e.dieselB != null) m['diesel_b'] = e.dieselB;
      if (e.dieselPremium != null) m['diesel_premium'] = e.dieselPremium;
      if (e.glp != null) m['glp'] = e.glp;
      if (e.gnc != null) m['gnc'] = e.gnc;
      return m;
    }).toList());
  }

  /// Decode JSON string from Isar back to entries.
  List<HistoricalPriceEntry> _decode(String itemsJson) {
    try {
      final list = json.decode(itemsJson) as List<dynamic>;
      return list
          .map((e) => HistoricalPriceEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (kDebugMode) print('[PriceHistoryService] Cache decode error: $e');
      return [];
    }
  }
}
