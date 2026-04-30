/// Isar entity for tracking cache freshness of historical price data.
///
/// This is a lightweight TTL metadata record — the actual price data points
/// live in [HistoricalPriceRecord]. We keep one entry per (stationId, interval)
/// to track when data was last fetched from the API.
///
/// Cache strategy:
/// - Short intervals (week1, month3) → refresh after 24h
/// - Long intervals (year1, year5) → refresh after 7 days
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
}
