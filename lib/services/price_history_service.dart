import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/fuel_type.dart';
import '../models/gas_station.dart';
import '../models/historical_price_entity.dart';
import 'database_service.dart';
import 'municipality_service.dart';

class PriceHistoryService {
  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;
  PriceHistoryService._internal();

  final DatabaseService _dbService = DatabaseService();
  final MunicipalityService _municipalityService = MunicipalityService();

  // ── API constants ──────────────────────────────────────────────────────────

  static const String _historicalEndpoint =
      '${ApiConstants.baseUrl}/EstacionesTerrestresHist/FiltroMunicipioProducto';

  /// Maximum number of concurrent HTTP requests issued to the Ministry API.
  /// Keeps the service respectful while remaining fast.
  static const int _maxConcurrent = 15;

  /// Maps each [FuelType] to the Ministry API's numeric product ID.
  /// Reference: GET /Listados/ProductosPetroliferos/
  static const Map<FuelType, int> _productIds = {
    FuelType.gasolina95: 1,
    FuelType.gasolina98: 3,
    FuelType.dieselA: 4,
    FuelType.dieselPremium: 5,
    FuelType.dieselB: 6,
    FuelType.glp: 8,
    FuelType.gnc: 9,
  };

  // ── Per-station fetch lock ─────────────────────────────────────────────────
  // Prevents duplicate concurrent requests for the same station.
  final Map<String, Future<void>> _locks = {};

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Returns historical prices for [station] between [startDate] and [endDate].
  ///
  /// Only fetches dates not already in the Isar cache. As a side-effect,
  /// prices for *all other stations in the same municipality* are also
  /// persisted — so the second station viewed in the same municipality is
  /// always served from cache.
  Future<List<HistoricalPriceEntity>> getPrices(
    GasStation station,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final stationId = station.id;

    // Wait for any in-flight fetch for this station to complete first.
    while (_locks.containsKey(stationId)) {
      await _locks[stationId];
    }

    final completer = Completer<void>();
    _locks[stationId] = completer.future;
    try {
      return await _getPricesInternal(station, startDate, endDate);
    } finally {
      completer.complete();
      _locks.remove(stationId);
    }
  }

  /// Convenience: fetch all available history (≤ 5 years).
  Future<List<HistoricalPriceEntity>> getAllTimePrices(
    GasStation station,
  ) async {
    final today = DateTime.now();
    final fiveYearsAgo = today.subtract(const Duration(days: 1825));
    return getPrices(station, fiveYearsAgo, today);
  }

  // ── Core fetch logic ───────────────────────────────────────────────────────

  Future<List<HistoricalPriceEntity>> _getPricesInternal(
    GasStation station,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final stationId = station.id;

    // Normalise to midnight.
    startDate = DateTime(startDate.year, startDate.month, startDate.day);
    endDate = DateTime(endDate.year, endDate.month, endDate.day);

    // The Ministry publishes data with ~1 day delay; don't request today.
    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (endDate.isAfter(yesterday)) endDate = yesterday;
    if (startDate.isAfter(endDate)) return [];

    // 1. Load whatever we already have in Isar for the target station.
    final existingData = await _dbService.getHistoricalPrices(
      stationId,
      startDate,
      endDate,
    );
    final existingDates = existingData.map((e) => _dateKey(e.date)).toSet();

    // 2. Drop empty records from the last 2 days — those may not have been
    //    published yet by the Ministry. They will be re-fetched automatically.
    final twoDaysAgo = DateTime(today.year, today.month, today.day - 2);
    existingData.removeWhere((e) {
      if (_isEmpty(e) && !e.date.isBefore(twoDaysAgo)) {
        existingDates.remove(_dateKey(e.date));
        return true;
      }
      return false;
    });

    // 3. Build the list of dates that need fetching.
    final missingDates = <DateTime>[];
    for (
      var d = startDate;
      !d.isAfter(endDate);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if (!existingDates.contains(_dateKey(d))) {
        missingDates.add(d);
      }
    }

    if (missingDates.isEmpty) {
      existingData.sort((a, b) => a.date.compareTo(b.date));
      return existingData;
    }

    // 4. Resolve the municipality ID (fast path: already on the model).
    String municipioId = station.municipioId;
    if (municipioId.isEmpty) {
      // Fallback for stations loaded from an older Isar schema that didn't
      // store municipioId. Performs one API call per province (cached).
      municipioId = await _municipalityService.getMunicipioId(
            station.municipality,
            station.province,
          ) ??
          '';
    }

    if (municipioId.isEmpty) {
      if (kDebugMode) {
        print(
          '[PriceHistoryService] Cannot resolve municipioId for station '
          '"${station.name}" (${station.municipality}, ${station.province}). '
          'Returning existing cache only.',
        );
      }
      existingData.sort((a, b) => a.date.compareTo(b.date));
      return existingData;
    }

    // 5. Determine which fuel types to fetch (only those the station sells).
    final fuelTypesToFetch = FuelType.values
        .where(
          (ft) => station.prices[ft] != null && _productIds.containsKey(ft),
        )
        .toList();

    if (fuelTypesToFetch.isEmpty) {
      // Station offers no recognisable fuels; fill cache with empty records.
      await _saveEmptyRecordsForStation(stationId, missingDates);
      existingData.sort((a, b) => a.date.compareTo(b.date));
      return existingData;
    }

    // 6. Build one (date, fuelType) task per missing combination.
    final tasks = <(DateTime, FuelType)>[
      for (final date in missingDates)
        for (final ft in fuelTypesToFetch) (date, ft),
    ];

    // 7. Execute all tasks through a bounded worker pool.
    //    Results are collected into rawResults synchronously (Dart single-thread).
    final rawResults = <(DateTime, FuelType, List<dynamic>?)>[];
    await _runWithConcurrency(tasks, (task) async {
      final (date, fuelType) = task;
      final rows = await _fetchDayFuel(municipioId, fuelType, date);
      rawResults.add((date, fuelType, rows));
    });

    // 8. Merge all responses.
    //    Key: "${ideess}_${dateKey}" → HistoricalPriceEntity
    //    This handles ALL stations returned in the municipality, not just the
    //    target one. Subsequent views of any sibling station hit Isar cache.
    final merged = <String, HistoricalPriceEntity>{};

    for (final (date, fuelType, rows) in rawResults) {
      if (rows == null) continue;
      for (final row in rows) {
        final ideess = (row['IDEESS'] as String? ?? '').trim();
        if (ideess.isEmpty) continue;

        final key = '${ideess}_${_dateKey(date)}';
        merged.putIfAbsent(
          key,
          () => HistoricalPriceEntity()..setStationDate(ideess, date),
        );
        _setFuelPrice(merged[key]!, fuelType, _parsePrice(row['PrecioProducto']));
      }
    }

    // 9. Ensure every missing date has a record for the target station —
    //    even if the API returned nothing — so we don't re-fetch it next time.
    for (final date in missingDates) {
      merged.putIfAbsent(
        '${stationId}_${_dateKey(date)}',
        () => HistoricalPriceEntity()..setStationDate(stationId, date),
      );
    }

    // 10. Persist to Isar in one batch.
    await _dbService.saveHistoricalPrices(merged.values.toList());

    // 11. Extract our target station's new records, merge with existing, sort.
    final newForTarget = merged.values
        .where((e) => e.stationId == stationId)
        .toList();
    existingData
      ..addAll(newForTarget)
      ..sort((a, b) => a.date.compareTo(b.date));

    return existingData;
  }

  // ── Concurrency control ────────────────────────────────────────────────────

  /// Processes all [tasks] using a fixed-size worker pool of [_maxConcurrent]
  /// workers. Each worker pulls from the shared queue until it is empty.
  Future<void> _runWithConcurrency<T>(
    List<T> tasks,
    Future<void> Function(T) work,
  ) async {
    if (tasks.isEmpty) return;
    final queue = Queue<T>.from(tasks);

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final task = queue.removeFirst();
        await work(task);
      }
    }

    final workerCount = min(_maxConcurrent, tasks.length);
    await Future.wait(List.generate(workerCount, (_) => worker()));
  }

  // ── Network ────────────────────────────────────────────────────────────────

  /// Fetches all stations in a municipality for a given fuel type and date.
  ///
  /// Endpoint: GET /EstacionesTerrestresByMunicipioProductoPrecio
  ///                /{idMunicipio}/{idProducto}/{DD-MM-YYYY}
  ///
  /// Returns the `ListaEESSPrecio` array, or null on error.
  Future<List<dynamic>?> _fetchDayFuel(
    String municipioId,
    FuelType fuelType,
    DateTime date,
  ) async {
    final productId = _productIds[fuelType]!;
    final dateStr = _apiDateFmt(date);
    final url = Uri.parse('$_historicalEndpoint/$dateStr/$municipioId/$productId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // The Ministry API can return ISO-8859-1; use latin1 for safety.
        final body = json.decode(latin1.decode(response.bodyBytes));
        if (body['ResultadoConsulta'] == 'OK') {
          return body['ListaEESSPrecio'] as List<dynamic>? ?? [];
        }
        if (kDebugMode) {
          print('[PriceHistoryService] API error for $url: ${body['ResultadoConsulta']}');
        }
        return null;
      }

      if (kDebugMode) {
        print('[PriceHistoryService] HTTP ${response.statusCode} for $url');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('[PriceHistoryService] Exception for $url: $e');
      }
      return null;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// ISO date key used as a set/map key: "YYYY-MM-DD".
  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Date string for the Ministry API: "DD-MM-YYYY".
  String _apiDateFmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.year}';

  bool _isEmpty(HistoricalPriceEntity e) =>
      e.priceGasolina95 == null &&
      e.priceGasolina98 == null &&
      e.priceDieselA == null &&
      e.priceDieselB == null &&
      e.priceDieselPremium == null &&
      e.priceGlp == null &&
      e.priceGnc == null;

  double? _parsePrice(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty) return null;
    return double.tryParse(s.replaceAll(',', '.'));
  }

  void _setFuelPrice(
    HistoricalPriceEntity entity,
    FuelType type,
    double? price,
  ) {
    switch (type) {
      case FuelType.gasolina95:
        entity.priceGasolina95 = price;
      case FuelType.gasolina98:
        entity.priceGasolina98 = price;
      case FuelType.dieselA:
        entity.priceDieselA = price;
      case FuelType.dieselB:
        entity.priceDieselB = price;
      case FuelType.dieselPremium:
        entity.priceDieselPremium = price;
      case FuelType.glp:
        entity.priceGlp = price;
      case FuelType.gnc:
        entity.priceGnc = price;
    }
  }

  Future<void> _saveEmptyRecordsForStation(
    String stationId,
    List<DateTime> dates,
  ) async {
    final empties = dates
        .map((d) => HistoricalPriceEntity()..setStationDate(stationId, d))
        .toList();
    await _dbService.saveHistoricalPrices(empties);
  }
}
