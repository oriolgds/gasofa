import 'package:isar_community/isar.dart';

part 'historical_price_entity.g.dart';

@collection
class HistoricalPriceEntity {
  Id id = Isar.autoIncrement;

  @Index()
  late String stationId;

  late DateTime date;

  // Prices
  double? priceGasolina95;
  double? priceGasolina98;
  double? priceDieselA;
  double? priceDieselB;
  double? priceDieselPremium;
  double? priceGlp;
  double? priceGnc;

  // Unique constraint ensures we don't have duplicates per station/day.
  // We can enforce uniqueness by manually combining stationId and date string
  // into a single hashed Id, or use Isar's unique index on multiple properties?
  // Isar composite unique index:
  @Index(unique: true, replace: true, composite: [CompositeIndex('date')])
  late String stationIdWithDate;

  HistoricalPriceEntity();

  // Helper method to enforce composite string for unique replacement
  void setStationDate(String stationId, DateTime date) {
    this.stationId = stationId;
    this.date = DateTime(date.year, date.month, date.day); // normalize to day
    this.stationIdWithDate =
        '${stationId}_${this.date.toIso8601String().split('T')[0]}';
  }
}
