/// Abstract interface for country-specific fuel price API adapters
library;

import '../../models/country.dart';
import '../../models/gas_station.dart';

abstract class FuelApiAdapter {
  /// Which country this adapter serves
  Country get country;

  /// Fetch all gas stations for this country.
  /// Used by bulk-loading countries (Portugal, Italy, UK).
  Future<List<GasStation>> fetchAllStations();
}

abstract class RegionalFuelApiAdapter extends FuelApiAdapter {
  /// Fetch gas stations by a region code (e.g., province or department).
  /// Used by regional-loading countries (France, Spain).
  Future<List<GasStation>> fetchStationsByRegion(String regionCode);
}
