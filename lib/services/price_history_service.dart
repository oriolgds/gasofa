import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/historical_price_entity.dart';
import 'database_service.dart';

class PriceHistoryService {
  final DatabaseService _dbService = DatabaseService();
  final String _baseUrl =
      'https://ioa3g2o76y275q3nmurn2zzn5m0zyxaq.lambda-url.eu-west-3.on.aws/';

  static final PriceHistoryService _instance = PriceHistoryService._internal();
  factory PriceHistoryService() => _instance;

  PriceHistoryService._internal();

  /// Gets the historical prices for a given time range.
  /// Only fetches missing dates from the network to save bandwidth.
  Future<List<HistoricalPriceEntity>> getPrices(
    String stationId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    // 1. Calculate ideal dates (ensure start <= end, strip time entirely)
    startDate = DateTime(startDate.year, startDate.month, startDate.day);
    endDate = DateTime(endDate.year, endDate.month, endDate.day);

    if (startDate.isAfter(endDate)) {
      return [];
    }

    // 2. Fetch existing cached dates for this interval
    final existingData = await _dbService.getHistoricalPrices(
      stationId,
      startDate,
      endDate,
    );

    // Read origin date
    final prefs = await SharedPreferences.getInstance();
    final originDateStr = prefs.getString('origin_date_$stationId');
    DateTime? originDate;
    if (originDateStr != null) {
      originDate = DateTime.tryParse(originDateStr);
    }

    // Check which dates we have
    final existingDates = existingData.map((e) => e.date).toSet();

    // 3. Find missing continuous gaps
    List<DateTime> missingDates = [];
    for (
      DateTime d = startDate;
      d.isBefore(endDate) || d.isAtSameMomentAs(endDate);
      d = d.add(const Duration(days: 1))
    ) {
      if (!existingDates.contains(d)) {
        missingDates.add(d);
      }
    }

    // Check if we hit the boundary of the station's existence
    if (originDate != null) {
      missingDates.removeWhere((d) => d.isBefore(originDate!));
    }

    // 4. Group into start/end chunks and fetch
    if (missingDates.isNotEmpty) {
      List<List<DateTime>> chunks = [];
      List<DateTime> currentChunk = [missingDates.first];

      for (int i = 1; i < missingDates.length; i++) {
        final prev = missingDates[i - 1];
        final curr = missingDates[i];
        if (curr.difference(prev).inDays == 1) {
          currentChunk.add(curr);
        } else {
          chunks.add(currentChunk);
          currentChunk = [curr];
        }
      }
      chunks.add(currentChunk);

      List<HistoricalPriceEntity> newEntities = [];
      for (var chunk in chunks) {
        final chunkStart = chunk.first;
        final chunkEnd = chunk.last;

        final fetched = await _fetchFromNetwork(
          stationId,
          chunkStart,
          chunkEnd,
        );

        if (fetched == null) {
          continue; // Error fetching, skip this chunk
        }

        if (fetched.isNotEmpty) {
          fetched.sort((a, b) => a.date.compareTo(b.date));
          final minDate = fetched.first.date;
          if (minDate.isAfter(chunkStart)) {
            if (originDate == null || minDate.isAfter(originDate)) {
              originDate = minDate;
              await prefs.setString('origin_date_$stationId', originDate.toIso8601String());
            }
          }
        } else {
          final newOrigin = chunkEnd.add(const Duration(days: 1));
          if (originDate == null || newOrigin.isAfter(originDate)) {
            originDate = newOrigin;
            await prefs.setString('origin_date_$stationId', originDate.toIso8601String());
          }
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
