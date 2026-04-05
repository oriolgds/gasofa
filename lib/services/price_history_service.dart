import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/historical_price_entity.dart';
import 'database_service.dart';
import 'preferences_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PriceHistoryService {
  final DatabaseService _dbService = DatabaseService();
  final String _baseUrl = dotenv.env['AWS_API_URL'] ?? '';

  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;

  PriceHistoryService._internal();

  final Map<String, Future<void>> _locks = {};

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Gets the historical prices for a given time range.
  /// Only fetches missing dates from the network to save bandwidth.
  Future<List<HistoricalPriceEntity>> getPrices(
    String stationId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    while (_locks.containsKey(stationId)) {
      await _locks[stationId];
    }

    final completer = Completer<void>();
    _locks[stationId] = completer.future;

    try {
      return await _getPricesInternal(stationId, startDate, endDate);
    } finally {
      completer.complete();
      _locks.remove(stationId);
    }
  }

  Future<List<HistoricalPriceEntity>> _getPricesInternal(
    String stationId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    // 1. Calculate ideal dates (ensure start <= end, strip time entirely)
    startDate = DateTime(startDate.year, startDate.month, startDate.day);
    endDate = DateTime(endDate.year, endDate.month, endDate.day);

    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    // The backend does not provide historical data for the current day.
    if (endDate.isAfter(yesterday)) {
      endDate = yesterday;
    }

    // The historical data collection only started on 2024-03-23.
    final globalStart = DateTime(2024, 3, 23);
    if (startDate.isBefore(globalStart)) {
      startDate = globalStart;
    }

    if (startDate.isAfter(endDate)) {
      return [];
    }

    // 2. Fetch existing cached dates for this interval
    final existingData = await _dbService.getHistoricalPrices(
      stationId,
      startDate,
      endDate,
    );

    // Check which dates we have
    final existingDates = existingData.map((e) => _dateKey(e.date)).toSet();

    // Determine if we should halt fetching before the earliest cached record
    final earliestRecord = await _dbService.getEarliestHistoricalPrice(
      stationId,
    );
    if (earliestRecord != null) {
      bool isEarliestEmpty =
          earliestRecord.priceGasolina95 == null &&
          earliestRecord.priceDieselA == null &&
          earliestRecord.priceGasolina98 == null &&
          earliestRecord.priceDieselB == null &&
          earliestRecord.priceDieselPremium == null &&
          earliestRecord.priceGlp == null &&
          earliestRecord.priceGnc == null;

      if (isEarliestEmpty && startDate.isBefore(earliestRecord.date)) {
        // We already know there is no data before earliestRecord.date.
        // Pad the cache with empty records locally to prevent redundant network calls.
        List<HistoricalPriceEntity> artificialEmpty = [];
        for (
          DateTime d = startDate;
          d.isBefore(earliestRecord.date);
          d = DateTime(d.year, d.month, d.day + 1)
        ) {
          if (!existingDates.contains(_dateKey(d))) {
            final emptyEntity = HistoricalPriceEntity()
              ..setStationDate(stationId, d);
            artificialEmpty.add(emptyEntity);
          }
        }

        if (artificialEmpty.isNotEmpty) {
          await _dbService.saveHistoricalPrices(artificialEmpty);
          existingData.addAll(artificialEmpty);
          for (var e in artificialEmpty) {
            existingDates.add(_dateKey(e.date));
          }
        }
      }
    }

    final now = DateTime.now();
    final fiveDaysAgo = DateTime(now.year, now.month, now.day - 5);
    final prefs = await PreferencesService.getInstance();
    final lastFetch = prefs.getLastHistoricalFetchTime(stationId);

    // Check if the last fetch was today (ignoring time)
    bool fetchedToday = false;
    if (lastFetch != null) {
      fetchedToday = lastFetch.year == now.year &&
                     lastFetch.month == now.month &&
                     lastFetch.day == now.day;
    }

    // We only heal/fetch once a day since historical data is immutable
    // and doesn't change throughout the current day.
    final shouldHeal = !fetchedToday;

    // Heal potentially corrupted DB entries (all nulls) within the last 5 days
    // where the server should have had data.
    if (shouldHeal) {
      existingData.removeWhere((e) {
        bool isEmpty =
            e.priceGasolina95 == null &&
            e.priceDieselA == null &&
            e.priceGasolina98 == null &&
            e.priceDieselB == null &&
            e.priceDieselPremium == null &&
            e.priceGlp == null &&
            e.priceGnc == null;
        if (isEmpty && !e.date.isBefore(fiveDaysAgo)) {
          existingDates.remove(_dateKey(e.date));
          return true;
        }
        return false;
      });
    }

    // 3. Find missing continuous gaps
    List<DateTime> missingDates = [];
    for (
      DateTime d = startDate;
      d.isBefore(endDate) || d.isAtSameMomentAs(endDate);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if (!existingDates.contains(_dateKey(d))) {
        missingDates.add(d);
      }
    }

    // 4. Group into start/end chunks and fetch
    if (missingDates.isNotEmpty) {
      List<List<DateTime>> chunks = [];
      List<DateTime> currentChunk = [missingDates.first];

      for (int i = 1; i < missingDates.length; i++) {
        final prev = missingDates[i - 1];
        final curr = missingDates[i];

        final expectedNext = DateTime(prev.year, prev.month, prev.day + 1);
        if (curr.isAtSameMomentAs(expectedNext)) {
          currentChunk.add(curr);
        } else {
          chunks.add(currentChunk);
          currentChunk = [curr];
        }
      }
      chunks.add(currentChunk);

      final fetchFutures = chunks.map((chunk) {
        return _fetchFromNetwork(stationId, chunk.first, chunk.last);
      }).toList();

      final fetchedResults = await Future.wait(fetchFutures);

      List<HistoricalPriceEntity> newEntities = [];
      for (int i = 0; i < chunks.length; i++) {
        final chunk = chunks[i];
        final fetched = fetchedResults[i];

        if (fetched == null) {
          continue; // Error fetching, skip this chunk
        }

        // 5. Build entities. We MUST fill "holes" with null prices
        // to prevent refetching dates the Lambda has no data for.
        final fetchedMap = {for (var e in fetched) e.date: e};

        for (DateTime d in chunk) {
          if (fetchedMap.containsKey(d)) {
            newEntities.add(fetchedMap[d]!);
          } else {
            final emptyEntity = HistoricalPriceEntity()
              ..setStationDate(stationId, d);
            newEntities.add(emptyEntity);
          }
        }
      }

      await _dbService.saveHistoricalPrices(newEntities);

      // Merge with existing data
      existingData.addAll(newEntities);

      // Update last fetch time to throttle healing logic and subsequent empty recent queries
      await prefs.setLastHistoricalFetchTime(stationId, DateTime.now());
    }

    // sort existingData by date
    existingData.sort((a, b) => a.date.compareTo(b.date));

    return existingData;
  }

  /// Special handler. "all" is effectively 5 years ago.
  Future<List<HistoricalPriceEntity>> getAllTimePrices(String stationId) async {
    final today = DateTime.now();
    final fiveYearsAgo = today.subtract(const Duration(days: 1825));
    return getPrices(stationId, fiveYearsAgo, today);
  }

  Future<List<HistoricalPriceEntity>?> _fetchFromNetwork(
    String stationId,
    DateTime start,
    DateTime end,
  ) async {
    final startStr = start.toIso8601String().split('T')[0];
    final endStr = end.toIso8601String().split('T')[0];

    final uri = Uri.parse(
      '$_baseUrl?stationId=$stationId&startDate=$startStr&endDate=$endStr',
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final items = data['items'] as List<dynamic>? ?? [];

        return items.map((item) {
          final dateStr = item['date'] as String;
          final date = DateTime.parse(dateStr);
          final entity = HistoricalPriceEntity()
            ..setStationDate(stationId, date)
            ..priceGasolina95 = (item['g95'] as num?)?.toDouble()
            ..priceGasolina98 = (item['g98'] as num?)?.toDouble()
            ..priceDieselA = (item['diesel'] as num?)?.toDouble()
            ..priceDieselPremium = (item['diesel_premium'] as num?)?.toDouble()
            ..priceGlp = (item['glp'] as num?)?.toDouble()
            ..priceGnc = (item['gnc'] as num?)?.toDouble();
          return entity;
        }).toList();
      } else {
        if (kDebugMode) {
          print(
            'Failed to load historical prices: ${response.statusCode} - ${response.body}',
          );
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching dynamic prices: $e");
      }
      return null;
    }
  }
}
