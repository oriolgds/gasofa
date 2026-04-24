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

// ── Public result type ─────────────────────────────────────────────────────

/// Emitted by [PriceHistoryService.watchPrices] as data arrives.
class HistoricalPriceResult {
  /// Price records for the target station, sorted ascending by date.
  /// May be a partial set while [isComplete] is false.
  final List<HistoricalPriceEntity> data;

  /// True when all dates in the requested range have been fetched (or confirmed
  /// empty). False while network requests are still in flight.
  final bool isComplete;

  const HistoricalPriceResult(this.data, {required this.isComplete});
}

// ── Internal cancellation token ────────────────────────────────────────────

class _CancellationToken {
  bool _cancelled = false;
  void cancel() => _cancelled = true;
  bool get isCancelled => _cancelled;
}

// ── Service ────────────────────────────────────────────────────────────────

class PriceHistoryService {
  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;
  PriceHistoryService._internal();

  final DatabaseService _dbService = DatabaseService();
  final MunicipalityService _municipalityService = MunicipalityService();

  // ── API constants ──────────────────────────────────────────────────────────

  static const String _historicalEndpoint =
      '${ApiConstants.baseUrl}/EstacionesTerrestresHist/FiltroMunicipioProducto';

  /// Parallel HTTP workers. 40 keeps the Ministry API happy while being fast.
  static const int _maxConcurrent = 40;

  /// Days per streaming chunk. Smaller = more frequent chart updates.
  /// At 40 workers, 14 days × ~4 fuels ≈ 56 tasks ≈ 2 parallel rounds.
  static const int _chunkDays = 14;

  /// Official Ministry product IDs. Verify against:
  /// GET /Listados/ProductosPetroliferos/
  static const Map<FuelType, int> _productIds = {
    FuelType.gasolina95: 1,
    FuelType.gasolina98: 3,
    FuelType.dieselA: 4,
    FuelType.dieselPremium: 5,
    FuelType.dieselB: 6,
    FuelType.glp: 8,
    FuelType.gnc: 9,
  };

  /// One active cancellation token per station. Calling [watchPrices] for the
  /// same station cancels any in-flight fetch immediately.
  final Map<String, _CancellationToken> _cancelTokens = {};

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Returns a [Stream] of [HistoricalPriceResult] that:
  ///
  /// 1. **Emits immediately** with whatever is already in Isar (instant UI).
  /// 2. **Emits again** after each 14-day chunk is fetched from the API
  ///    (most-recent dates first, so the right side of the chart fills first).
  /// 3. **Emits `isComplete: true`** when all missing dates have been loaded.
  ///
  /// Calling this again for the same station cancels the previous fetch.
  Stream<HistoricalPriceResult> watchPrices(
    GasStation station,
    DateTime startDate,
    DateTime endDate,
  ) {
    _cancelTokens[station.id]?.cancel();
    final token = _CancellationToken();
    _cancelTokens[station.id] = token;
    return _streamPrices(station, startDate, endDate, token);
  }

  /// Convenience: waits for the complete result. Prefer [watchPrices] in UI.
  Future<List<HistoricalPriceEntity>> getPrices(
    GasStation station,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final completer = Completer<List<HistoricalPriceEntity>>();
    List<HistoricalPriceEntity> latestData = [];

    final subscription = watchPrices(station, startDate, endDate).listen(
      (r) {
        latestData = r.data;
        if (r.isComplete && !completer.isCompleted) {
          completer.complete(latestData);
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.complete(latestData);
        }
      },
      onError: (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      },
      cancelOnError: true,
    );

    final result = await completer.future;
    await subscription.cancel();
    return result;
  }

  /// Fetch up to 5 years of history.
  Future<List<HistoricalPriceEntity>> getAllTimePrices(GasStation station) {
    final today = DateTime.now();
    return getPrices(
      station,
      today.subtract(const Duration(days: 1825)),
      today,
    );
  }

  // ── Core streaming logic ───────────────────────────────────────────────────

  Stream<HistoricalPriceResult> _streamPrices(
    GasStation station,
    DateTime startDate,
    DateTime endDate,
    _CancellationToken token,
  ) async* {
    final stationId = station.id;

    // Normalise dates to midnight
    startDate = DateTime(startDate.year, startDate.month, startDate.day);
    endDate = DateTime(endDate.year, endDate.month, endDate.day);

    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    if (endDate.isAfter(yesterday)) endDate = yesterday;
    if (startDate.isAfter(endDate)) {
      yield const HistoricalPriceResult([], isComplete: true);
      return;
    }

    // 1. Load existing Isar records
    final dbData = await _dbService.getHistoricalPrices(
      stationId,
      startDate,
      endDate,
    );

    // 2. Heal: drop empty records from the last 2 days (API publish delay)
    final twoDaysAgo = DateTime(today.year, today.month, today.day - 2);
    final existingDates = <String>{};
    final currentData = <HistoricalPriceEntity>[];

    for (final e in dbData) {
      if (_isEmpty(e) && !e.date.isBefore(twoDaysAgo)) continue;
      existingDates.add(_dateKey(e.date));
      currentData.add(e);
    }
    currentData.sort((a, b) => a.date.compareTo(b.date));

    // 3. Emit cached data immediately — zero network latency for the UI
    yield HistoricalPriceResult(List.from(currentData), isComplete: false);

    if (token.isCancelled) return;

    // 4. Compute target dates with a maximum number of divisions
    final totalDays = endDate.difference(startDate).inDays + 1;
    final int minStep = max(1, (totalDays / 150).ceil());

    final targetDates = <DateTime>[];
    for (var i = 0; i < totalDays; i += minStep) {
      targetDates.add(DateTime(startDate.year, startDate.month, startDate.day + i));
    }
    if (targetDates.isEmpty || !targetDates.last.isAtSameMomentAs(endDate)) {
      targetDates.add(endDate);
    }

    final missingDates = targetDates
        .where((d) => !existingDates.contains(_dateKey(d)))
        .toList();

    if (missingDates.isEmpty) {
      yield HistoricalPriceResult(currentData, isComplete: true);
      return;
    }

    // 5. Resolve municipioId (fast path: already on the model)
    String municipioId = station.municipioId;
    if (municipioId.isEmpty) {
      // Fallback for stations from older Isar schema without municipioId
      municipioId =
          await _municipalityService.getMunicipioId(
            station.municipality,
            station.province,
          ) ??
          '';
    }
    if (municipioId.isEmpty || token.isCancelled) {
      yield HistoricalPriceResult(currentData, isComplete: true);
      return;
    }

    // 6. Only fetch fuel types the station currently sells
    final fuelTypesToFetch = FuelType.values
        .where(
          (ft) => station.prices[ft] != null && _productIds.containsKey(ft),
        )
        .toList();

    if (fuelTypesToFetch.isEmpty) {
      await _saveEmptyRecords(stationId, missingDates);
      yield HistoricalPriceResult(currentData, isComplete: true);
      return;
    }

    // 7. Process in chunks.
    // Reorder missingDates using a bisection algorithm.
    // This ensures that when chunks are processed, the fetched dates span the
    // entire requested time frame immediately and progressively fill in details,
    // showing a precise graph early on.
    final List<DateTime> orderedDates = _bisectOrder(missingDates);

    for (int i = 0; i < orderedDates.length; i += _chunkDays) {
      if (token.isCancelled) return;

      final chunkDates = orderedDates.sublist(
        i,
        min(i + _chunkDays, orderedDates.length),
      );

      // Build (date, fuelType) task list for this chunk
      final tasks = [
        for (final d in chunkDates)
          for (final ft in fuelTypesToFetch) (d, ft),
      ];

      // Execute all tasks in the bounded worker pool
      final rawResults = <(DateTime, FuelType, List<dynamic>?)>[];
      await _runWithConcurrency(tasks, (task) async {
        if (token.isCancelled) return;
        final (date, ft) = task;
        rawResults.add((date, ft, await _fetchDayFuel(municipioId, ft, date)));
      });

      if (token.isCancelled) return;

      // Merge into HistoricalPriceEntity objects.
      // Saves ALL stations in the municipality (cross-station cache):
      // viewing any sibling station later will be instant.
      final merged = <String, HistoricalPriceEntity>{};
      for (final (date, ft, rows) in rawResults) {
        if (rows == null) continue;
        for (final row in rows) {
          final ideess = (row['IDEESS'] as String? ?? '').trim();
          if (ideess.isEmpty) continue;
          final key = '${ideess}_${_dateKey(date)}';
          merged.putIfAbsent(
            key,
            () => HistoricalPriceEntity()..setStationDate(ideess, date),
          );
          _setFuelPrice(merged[key]!, ft, _parsePrice(row['PrecioProducto']));
        }
      }

      // Ensure every date in this chunk has a record for the target station
      // (even if empty) to prevent re-fetching dates with no Ministry data
      for (final d in chunkDates) {
        merged.putIfAbsent(
          '${stationId}_${_dateKey(d)}',
          () => HistoricalPriceEntity()..setStationDate(stationId, d),
        );
      }

      // Persist in one Isar batch
      await _dbService.saveHistoricalPrices(merged.values.toList());

      if (token.isCancelled) return;

      // Update the in-memory snapshot for the target station
      final newForStation = merged.values
          .where((e) => e.stationId == stationId)
          .toList();
      final updatedKeys = newForStation.map((e) => _dateKey(e.date)).toSet();
      currentData
        ..removeWhere((e) => updatedKeys.contains(_dateKey(e.date)))
        ..addAll(newForStation)
        ..sort((a, b) => a.date.compareTo(b.date));

      final isLast = i + _chunkDays >= orderedDates.length;
      yield HistoricalPriceResult(List.from(currentData), isComplete: isLast);
    }
  }

  List<DateTime> _bisectOrder(List<DateTime> sorted) {
    if (sorted.isEmpty) return [];
    if (sorted.length <= 2) return sorted.reversed.toList(); // newest first
    final result = <DateTime>[];
    // always start with the newest and oldest to frame the chart
    result.add(sorted.last);
    result.add(sorted.first);

    final queue =
        Queue<(int, int)>(); // start, end (inclusive bounds of inner elements)
    queue.add((1, sorted.length - 2));

    while (queue.isNotEmpty) {
      final (start, end) = queue.removeFirst();
      if (start > end) continue;
      final mid = start + ((end - start) ~/ 2);
      result.add(sorted[mid]);
      if (start <= mid - 1) queue.add((start, mid - 1));
      if (mid + 1 <= end) queue.add((mid + 1, end));
    }
    return result;
  }

  // ── Concurrency ────────────────────────────────────────────────────────────

  /// Worker-pool: drains [tasks] with at most [_maxConcurrent] concurrent
  /// workers. Each worker pulls from the shared queue until it is empty.
  Future<void> _runWithConcurrency<T>(
    List<T> tasks,
    Future<void> Function(T) work,
  ) async {
    if (tasks.isEmpty) return;
    final queue = Queue<T>.from(tasks);

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        await work(queue.removeFirst());
      }
    }

    await Future.wait(
      List.generate(min(_maxConcurrent, tasks.length), (_) => worker()),
    );
  }

  // ── Network ────────────────────────────────────────────────────────────────

  /// GET /EstacionesTerrestresHist/FiltroMunicipioProducto/{date}/{municipioId}/{productId}
  Future<List<dynamic>?> _fetchDayFuel(
    String municipioId,
    FuelType fuelType,
    DateTime date,
  ) async {
    final url = Uri.parse(
      '$_historicalEndpoint/${_apiDateFmt(date)}/$municipioId/${_productIds[fuelType]!}',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final body = json.decode(latin1.decode(response.bodyBytes));
        if (body['ResultadoConsulta'] == 'OK') {
          return body['ListaEESSPrecio'] as List<dynamic>? ?? [];
        }
      } else if (kDebugMode) {
        print('[PriceHistoryService] HTTP ${response.statusCode} → $url');
      }
    } catch (e) {
      if (kDebugMode) print('[PriceHistoryService] Error → $url: $e');
    }
    return null;
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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

  double? _parsePrice(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : double.tryParse(s.replaceAll(',', '.'));
  }

  void _setFuelPrice(HistoricalPriceEntity e, FuelType ft, double? price) {
    switch (ft) {
      case FuelType.gasolina95:
        e.priceGasolina95 = price;
      case FuelType.gasolina98:
        e.priceGasolina98 = price;
      case FuelType.dieselA:
        e.priceDieselA = price;
      case FuelType.dieselB:
        e.priceDieselB = price;
      case FuelType.dieselPremium:
        e.priceDieselPremium = price;
      case FuelType.glp:
        e.priceGlp = price;
      case FuelType.gnc:
        e.priceGnc = price;
    }
  }

  Future<void> _saveEmptyRecords(String stationId, List<DateTime> dates) =>
      _dbService.saveHistoricalPrices(
        dates
            .map((d) => HistoricalPriceEntity()..setStationDate(stationId, d))
            .toList(),
      );
}
