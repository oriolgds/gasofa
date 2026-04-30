/// Isar entity for caching historical price data fetched from the Lambda API.
/// 
/// We cache per (stationId, interval) so that:
/// - Short intervals (week1, month3) are refreshed after 24h
/// - Long intervals (year1, year5) are refreshed after 7 days
/// 
/// Historical data is immutable (past prices never change), so this cache
/// is highly effective at eliminating redundant API calls.
library;

import 'package:isar_community/isar.dart';

part 'history_cache_entity.g.dart';

@collection
class HistoryCacheEntity {
  Id id = Isar.autoIncrement;

  /// Composite unique key: "stationId_interval" e.g. "12345_month3"
  @Index(unique: true, replace: true)
  late String cacheKey;

  late String stationId;
  late String interval;

  /// When this cache entry was fetched from the API
  late DateTime cachedAt;

  /// JSON-encoded list of price entries from the API response.
  /// Format: '[{"date":"2024-01-01","g95":1.629,...},...]'
  late String itemsJson;
}
