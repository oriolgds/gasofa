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
///
/// Transmission optimisation:
/// - Requests MessagePack (binary) from the Lambda for ~60-70% smaller payloads.
/// - Falls back to JSON transparently if the server doesn't support it yet.
library;

import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:msgpack_dart/msgpack_dart.dart' as msgpack;
import 'remote_config_service.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/historical_price_entry.dart';
import '../models/historical_price_record.dart';
import '../models/history_cache_entity.dart';
import '../models/fast_hash.dart';
import 'database_service.dart';
import 'cloudflare_verification_service.dart';
import 'adapters/andorra_adapter.dart';

class PriceHistoryService {
  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;
  PriceHistoryService._internal();

  static const _platform = MethodChannel('com.oriolgds/gasofa/play_integrity');
  final DatabaseService _db = DatabaseService();
  final RemoteConfigService _remoteConfig = RemoteConfigService();

  // ── Cache TTLs ─────────────────────────────────────────────────────────────

  /// Short intervals: refresh after 24h (new days may have appeared).
  static const _shortIntervals = {'week1', 'month1', 'month3'};
  static const _shortTtl = Duration(hours: 24);

  /// Long intervals: refresh after 7 days (almost all data is historical).
  static const _longTtl = Duration(days: 7);

  // ── API ────────────────────────────────────────────────────────────────────

  String get _apiBaseUrl {
    String url = _remoteConfig.getString('api_url');
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (!url.endsWith('/history')) {
      url = '$url/history';
    }
    return url;
  }

  String get _appToken => _remoteConfig.getString('history_app_token');

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Returns historical prices for [stationId] at the given [interval].
  ///
  /// Serves from Isar cache if the entry is still fresh. Otherwise,
  /// fetches from the Lambda API (or Andorra FeatureServer) and stores the result in Isar.
  Future<List<HistoricalPriceEntry>> getHistory(
    String stationId,
    String interval,
  ) async {
    if (stationId.isEmpty) return [];

    // 1. Check Isar TTL metadata
    final meta = await _db.getHistoryCacheMeta(stationId, interval);
    if (meta != null && _isFresh(meta, interval)) {
      if (kDebugMode) {
        debugPrint(
          '[PriceHistoryService] Cache hit for $stationId/$interval '
          '(cached ${_age(meta.cachedAt)} ago)',
        );
      }
      // Read structured records from Isar — no JSON decode needed
      final records = await _db.getHistoryRecords(stationId, interval);
      return records.map(_recordToEntry).toList();
    }

    // 2. Fetch from API (Andorra FeatureServer or Spain Lambda API)
    if (kDebugMode) {
      debugPrint(
        '[PriceHistoryService] Fetching $stationId/$interval from API...',
      );
    }
    final entries = stationId.startsWith('AD-')
        ? await _fetchAndorraHistory(stationId, interval)
        : await _fetchFromApi(stationId, interval);

    // 3. Cache result in Isar as structured records
    if (entries.isNotEmpty) {
      final records = entries
          .map((e) => _entryToRecord(e, stationId, interval))
          .toList();
      await _db.saveHistoryRecords(stationId, interval, records);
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

  /// Appends or updates the current day's price from [station] into [history].
  List<HistoricalPriceEntry> appendCurrentPrice(
    List<HistoricalPriceEntry> history,
    GasStation station,
  ) {
    final hasAnyPrice = FuelType.values.any((f) => station.getPrice(f) != null);
    if (!hasAnyPrice) return history;

    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    final todayEntry = HistoricalPriceEntry(
      date: todayDate,
      g95: station.getPrice(FuelType.gasolina95),
      g98: station.getPrice(FuelType.gasolina98),
      diesel: station.getPrice(FuelType.dieselA),
      dieselB: station.getPrice(FuelType.dieselB),
      dieselPremium: station.getPrice(FuelType.dieselPremium),
      glp: station.getPrice(FuelType.glp),
      gnc: station.getPrice(FuelType.gnc),
      gasoilCalefaccio: station.getPrice(FuelType.gasoilCalefaccio),
    );

    final updated = List<HistoricalPriceEntry>.from(history);

    final existingIndex = updated.indexWhere(
      (e) =>
          e.date.year == todayDate.year &&
          e.date.month == todayDate.month &&
          e.date.day == todayDate.day,
    );

    if (existingIndex != -1) {
      final existing = updated[existingIndex];
      updated[existingIndex] = HistoricalPriceEntry(
        date: existing.date,
        g95: station.getPrice(FuelType.gasolina95) ?? existing.g95,
        g98: station.getPrice(FuelType.gasolina98) ?? existing.g98,
        diesel: station.getPrice(FuelType.dieselA) ?? existing.diesel,
        dieselB: station.getPrice(FuelType.dieselB) ?? existing.dieselB,
        dieselPremium:
            station.getPrice(FuelType.dieselPremium) ?? existing.dieselPremium,
        glp: station.getPrice(FuelType.glp) ?? existing.glp,
        gnc: station.getPrice(FuelType.gnc) ?? existing.gnc,
        gasoilCalefaccio:
            station.getPrice(FuelType.gasoilCalefaccio) ??
            existing.gasoilCalefaccio,
      );
    } else {
      updated.add(todayEntry);
    }

    updated.sort((a, b) => a.date.compareTo(b.date));
    return updated;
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

  Future<String?> _getPlayIntegrityToken() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedToken = prefs.getString('play_integrity_token');
    final tokenTime = prefs.getInt('play_integrity_token_time') ?? 0;

    // Cache for 2 hours
    if (cachedToken != null &&
        DateTime.now().millisecondsSinceEpoch - tokenTime <
            2 * 60 * 60 * 1000) {
      return cachedToken;
    }

    try {
      final random = Random.secure();
      final bytes = List<int>.generate(32, (_) => random.nextInt(256));
      final nonce = base64UrlEncode(bytes).replaceAll('=', '');

      final String? token = await _platform.invokeMethod(
        'requestIntegrityToken',
        {'nonce': nonce},
      );
      if (token != null) {
        await prefs.setString('play_integrity_token', token);
        await prefs.setInt(
          'play_integrity_token_time',
          DateTime.now().millisecondsSinceEpoch,
        );
      }
      return token;
    } catch (e) {
      if (kDebugMode) debugPrint('[PriceHistoryService] Integrity Error: $e');
      return null;
    }
  }

  Future<void> _clearCachedPlayIntegrityToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('play_integrity_token');
      await prefs.remove('play_integrity_token_time');
    } catch (_) {}
  }

  // ── API fetch (MessagePack with JSON fallback) ────────────────────────────

  Future<List<HistoricalPriceEntry>> _fetchFromApi(
    String stationId,
    String interval,
  ) async {
    await _remoteConfig.load();
    String? integrityToken;
    String? cloudflareToken;
    final isLongInterval = ['year1', 'year2', 'year5'].contains(interval);

    if (kIsWeb) {
      cloudflareToken = await CloudflareVerificationService()
          .getCloudflareToken();
    } else if (isLongInterval) {
      integrityToken = await _getPlayIntegrityToken();
      // If Play Integrity is unavailable or fails, use fallback verification token
      if (integrityToken == null || integrityToken.isEmpty) {
        cloudflareToken = await CloudflareVerificationService()
            .getCloudflareToken();
      }
    }

    final queryParams = <String, String>{
      'stationId': stationId,
      'interval': interval,
    };
    if (_appToken.isNotEmpty) {
      queryParams['token'] = _appToken;
    }
    if (cloudflareToken != null && cloudflareToken.isNotEmpty) {
      queryParams['cf_token'] = cloudflareToken;
    }

    final baseUrl = _apiBaseUrl;
    final baseUri = Uri.parse(baseUrl);
    final uri = baseUri.replace(
      queryParameters: {...baseUri.queryParameters, ...queryParams},
    );

    try {
      final Map<String, String>? headers;
      if (kIsWeb) {
        // On Web, omit custom headers to execute simple GET requests without CORS preflight failures.
        headers = null;
      } else {
        headers = <String, String>{
          'Accept': 'application/x-msgpack',
          if (_appToken.isNotEmpty) 'X-App-Token': _appToken,
          if (integrityToken != null && integrityToken.isNotEmpty)
            'X-Play-Integrity': integrityToken,
          if (cloudflareToken != null && cloudflareToken.isNotEmpty)
            'X-Cloudflare-Token': cloudflareToken,
        };
      }

      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[PriceHistoryService] HTTP ${response.statusCode} → $uri',
          );
        }
        if (response.statusCode == 403 && integrityToken != null) {
          // Invalidate cached integrity token so future requests do not re-send a rejected token
          await _clearCachedPlayIntegrityToken();
        }
        return [];
      }

      final contentType = response.headers['content-type'] ?? '';
      final List<dynamic> items;

      if (contentType.contains('application/x-msgpack')) {
        // Binary response — decode MessagePack
        if (kDebugMode) {
          debugPrint(
            '[PriceHistoryService] Decoding msgpack '
            '(${response.bodyBytes.length} bytes)',
          );
        }
        final body =
            msgpack.deserialize(Uint8List.fromList(response.bodyBytes)) as Map;
        items = (body['items'] as List?) ?? [];
      } else {
        // JSON fallback
        final body = json.decode(response.body) as Map<String, dynamic>;
        items = body['items'] as List<dynamic>? ?? [];
      }

      return items
          .map((e) => HistoricalPriceEntry.fromJson(_toStringDynamicMap(e)))
          .where((e) => !e.isEmpty)
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('[PriceHistoryService] Error: $e');
      return [];
    }
  }

  /// MessagePack maps may have non-String keys; normalise to `Map<String, dynamic>`.
  static Map<String, dynamic> _toStringDynamicMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return <String, dynamic>{};
  }

  // ── Isar ↔ HistoricalPriceEntry conversion ────────────────────────────────

  /// Convert an Isar record to the in-memory entry used by the UI.
  HistoricalPriceEntry _recordToEntry(HistoricalPriceRecord r) {
    return HistoricalPriceEntry(
      date: r.date,
      g95: r.g95,
      g98: r.g98,
      diesel: r.diesel,
      dieselB: r.dieselB,
      dieselPremium: r.dieselPremium,
      glp: r.glp,
      gnc: r.gnc,
      gasoilCalefaccio: r.gasoilCalefaccio,
    );
  }

  /// Convert an API entry to an Isar record for structured caching.
  HistoricalPriceRecord _entryToRecord(
    HistoricalPriceEntry e,
    String stationId,
    String interval,
  ) {
    return HistoricalPriceRecord()
      ..id = fastHash(
        '${stationId}_${interval}_${e.date.millisecondsSinceEpoch}',
      )
      ..stationId = stationId
      ..interval = interval
      ..date = e.date
      ..g95 = e.g95
      ..g98 = e.g98
      ..diesel = e.diesel
      ..dieselB = e.dieselB
      ..dieselPremium = e.dieselPremium
      ..glp = e.glp
      ..gnc = e.gnc
      ..gasoilCalefaccio = e.gasoilCalefaccio;
  }

  /// Fetch historical price records for Andorra from Govern d'Andorra ArcGIS FeatureServer (Layer 2)
  Future<List<HistoricalPriceEntry>> _fetchAndorraHistory(
    String stationId,
    String interval,
  ) async {
    final idIPE = stationId.replaceFirst('AD-', '');
    final days = switch (interval) {
      'week1' => 7,
      'month1' => 30,
      'month3' => 90,
      'month9' => 270,
      'year1' => 365,
      'year2' => 730,
      'year5' => 1825,
      _ => 30,
    };
    final minDate = DateTime.now().subtract(Duration(days: days));
    final minTimestamp = minDate.millisecondsSinceEpoch;

    const url =
        'https://sig.govern.ad/server/rest/services/CARBURANTS/CARBURANTS/FeatureServer/2/query';
    final uri = Uri.parse(url).replace(
      queryParameters: {
        'where': 'idIPE=$idIPE AND DataInici>=$minTimestamp',
        'outFields': 'DataInici,idProducte,PREU',
        'orderByFields': 'DataInici ASC',
        'returnGeometry': 'false',
        'f': 'json',
      },
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
              'Accept': 'application/json, text/plain, */*',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        if (kDebugMode) {
          debugPrint(
            '[PriceHistoryService] Andorra history HTTP error: ${response.statusCode}',
          );
        }
        return [];
      }

      final data =
          json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>? ?? [];
      if (features.isEmpty) return [];

      // Group records by calendar day
      final Map<DateTime, Map<FuelType, double>> dayMap = {};

      for (final feat in features) {
        if (feat is! Map<String, dynamic>) continue;
        final attrs = feat['attributes'] as Map<String, dynamic>?;
        if (attrs == null) continue;

        final ts = attrs['DataInici'];
        if (ts == null) continue;
        final ms = ts is num ? ts.toInt() : int.tryParse(ts.toString());
        if (ms == null) continue;

        final dt = DateTime.fromMillisecondsSinceEpoch(ms);
        final dayKey = DateTime(dt.year, dt.month, dt.day);

        final idProducte = (attrs['idProducte'] as num?)?.toInt();
        final preu = (attrs['PREU'] as num?)?.toDouble();
        if (idProducte == null || preu == null || preu == 0.0) continue;

        final fuelType = AndorraAdapter.mapProductIdToFuelType(idProducte);
        if (fuelType != null) {
          dayMap.putIfAbsent(dayKey, () => {})[fuelType] = preu;
        }
      }

      final entries = dayMap.entries.map((entry) {
        final prices = entry.value;
        return HistoricalPriceEntry(
          date: entry.key,
          g95: prices[FuelType.gasolina95],
          g98: prices[FuelType.gasolina98],
          diesel: prices[FuelType.dieselA],
          dieselB: prices[FuelType.dieselB],
          dieselPremium: prices[FuelType.dieselPremium],
          glp: prices[FuelType.glp],
          gnc: prices[FuelType.gnc],
          gasoilCalefaccio: prices[FuelType.gasoilCalefaccio],
        );
      }).toList();

      entries.sort((a, b) => a.date.compareTo(b.date));
      return entries;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PriceHistoryService] Error fetching Andorra history: $e');
      }
      return [];
    }
  }
}
