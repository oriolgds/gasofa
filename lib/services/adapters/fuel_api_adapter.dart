/// Abstract interface for country-specific fuel price API adapters
library;

import '../../models/country.dart';
import '../../models/gas_station.dart';

abstract class FuelApiAdapter {
  /// Which country this adapter serves
  Country get country;

  /// Fetch all gas stations for this country.
  /// Used by bulk-loading countries (France, Portugal, Italy, UK).
  Future<List<GasStation>> fetchAllStations();
}
