import '../models/gas_station.dart';

class RefuelStop {
  final GasStation station;
  final double extraDistanceKm;
  final double pricePerLiter;
  final double litersToFill;
  final double cost;
  final double distanceFromOriginKm;

  const RefuelStop({
    required this.station,
    required this.extraDistanceKm,
    required this.pricePerLiter,
    required this.litersToFill,
    required this.cost,
    required this.distanceFromOriginKm,
  });
}

class RefuelStrategy {
  final int numberOfStops;
  final List<RefuelStop> stops;
  final double totalCost;
  final double totalSavings;
  final bool isProfitable;

  const RefuelStrategy({
    required this.numberOfStops,
    required this.stops,
    required this.totalCost,
    required this.totalSavings,
    required this.isProfitable,
  });
}
