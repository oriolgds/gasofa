/// Isar collection for cached historical price data points.
///
/// Each record represents a single day's fuel prices for a given station
/// and interval. Replaces the old approach of storing a JSON blob in
/// [HistoryCacheEntity.itemsJson].
///
/// Indexed on (stationId, interval) for fast batch queries, and on
/// (stationId, interval, date) for range lookups.
library;

import 'package:isar_plus/isar_plus.dart';

part 'historical_price_record.g.dart';

@collection
class HistoricalPriceRecord {
  int id = 0;

  /// The station this price belongs to (e.g., "12345").
  @Index(composite: ['interval'], hash: true)
  late String stationId;

  /// The interval this was fetched for (e.g., "month3", "year5").
  late String interval;

  /// The date of this price entry.
  late DateTime date;

  // ── Fuel prices (€/L) ─────────────────────────────────────────────────────

  double? g95;
  double? g98;
  double? diesel;
  double? dieselB;
  double? dieselPremium;
  double? glp;
  double? gnc;
  double? gasoilCalefaccio;
}
