import 'package:isar_plus/isar_plus.dart';
import 'gas_station.dart';
import 'fuel_type.dart';
import 'country.dart';
import 'fast_hash.dart';

part 'station_entity.g.dart';

@collection
class StationEntity {
  int id = 0;

  @Index(unique: true)
  late String ideess;

  late String name;
  late String address;
  late String postalCode;
  late String locality;
  late String municipality;

  /// Optional numeric municipality ID retained for historical-price queries.
  late String municipioId;

  @Index()
  late String province;

  late double latitude;

  late double longitude;

  late String schedule;

  // Store prices as a flat list mapping to the FuelType enum indices
  late List<double?> prices;

  @Index()
  late String countryCode;

  late String? logoUrl;

  StationEntity();

  StationEntity.fromGasStation(GasStation station) {
    id = fastHash(station.id);
    ideess = station.id;
    name = station.name;
    address = station.address;
    postalCode = station.postalCode;
    locality = station.locality;
    municipality = station.municipality;
    municipioId = station.municipioId;
    province = station.province;
    latitude = station.latitude;
    longitude = station.longitude;
    schedule = station.schedule;
    logoUrl = station.logoUrl;
    countryCode = station.country.code;

    // Convert Map<FuelType, double?> to a List<double?> where index matches enum value
    prices = List.filled(FuelType.values.length, null);
    for (final fuel in FuelType.values) {
      prices[fuel.index] = station.prices[fuel];
    }
  }

  GasStation toGasStation() {
    // Reconstruct the Map<FuelType, double?>
    final Map<FuelType, double?> pricesMap = {};
    for (final fuel in FuelType.values) {
      if (fuel.index < prices.length) {
        pricesMap[fuel] = prices[fuel.index];
      }
    }

    return GasStation(
      id: ideess,
      name: name,
      address: address,
      postalCode: postalCode,
      locality: locality,
      municipality: municipality,
      municipioId: municipioId,
      province: province,
      latitude: latitude,
      longitude: longitude,
      schedule: schedule,
      logoUrl: logoUrl,
      prices: pricesMap,
      country: Country.fromCode(countryCode) ?? Country.spain,
    );
  }
}
