/// Simple data class for historical price entries from the server API.
/// Unlike the old HistoricalPriceEntity, this is NOT an Isar model —
/// data lives in DynamoDB and is fetched via the Lambda endpoint.
library;

import '../models/fuel_type.dart';

class HistoricalPriceEntry {
  final DateTime date;
  final double? g95;
  final double? g98;
  final double? diesel;
  final double? dieselB;
  final double? dieselPremium;
  final double? glp;
  final double? gnc;
  final double? gasoilCalefaccio;

  const HistoricalPriceEntry({
    required this.date,
    this.g95,
    this.g98,
    this.diesel,
    this.dieselB,
    this.dieselPremium,
    this.glp,
    this.gnc,
    this.gasoilCalefaccio,
  });

  factory HistoricalPriceEntry.fromJson(Map<String, dynamic> json) {
    return HistoricalPriceEntry(
      date: DateTime.parse(json['date'] as String),
      g95: (json['g95'] as num?)?.toDouble(),
      g98: (json['g98'] as num?)?.toDouble(),
      diesel: (json['diesel'] as num?)?.toDouble(),
      dieselB: (json['diesel_b'] as num?)?.toDouble(),
      dieselPremium: (json['diesel_premium'] as num?)?.toDouble(),
      glp: (json['glp'] as num?)?.toDouble(),
      gnc: (json['gnc'] as num?)?.toDouble(),
      gasoilCalefaccio: (json['gasoil_calefaccio'] as num?)?.toDouble(),
    );
  }

  /// Get price for a specific fuel type.
  double? getPrice(FuelType type) {
    switch (type) {
      case FuelType.gasolina95:
        return g95;
      case FuelType.gasolina98:
        return g98;
      case FuelType.dieselA:
        return diesel;
      case FuelType.dieselB:
        return dieselB;
      case FuelType.dieselPremium:
        return dieselPremium;
      case FuelType.glp:
        return glp;
      case FuelType.gnc:
        return gnc;
      case FuelType.gasoilCalefaccio:
        return gasoilCalefaccio;
    }
  }

  /// True if all prices are null (empty record).
  bool get isEmpty =>
      g95 == null &&
      g98 == null &&
      diesel == null &&
      dieselB == null &&
      dieselPremium == null &&
      glp == null &&
      gnc == null &&
      gasoilCalefaccio == null;
}
