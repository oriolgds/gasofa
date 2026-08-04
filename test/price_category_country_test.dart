import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gasofa/models/country.dart';
import 'package:gasofa/models/fuel_type.dart';
import 'package:gasofa/models/gas_station.dart';
import 'package:gasofa/providers/gas_stations_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Country-based price categorization tests', () {
    final spanishStations = [
      GasStation(
        id: 'es1',
        name: 'Cheap ES',
        address: 'ES Addr 1',
        postalCode: '28001',
        locality: 'Madrid',
        municipality: 'Madrid',
        province: 'Madrid',
        municipioId: '1',
        latitude: 40.41,
        longitude: -3.70,
        schedule: '24H',
        country: Country.spain,
        prices: {FuelType.gasolina95: 1.400},
      ),
      GasStation(
        id: 'es2',
        name: 'Mid ES',
        address: 'ES Addr 2',
        postalCode: '28002',
        locality: 'Madrid',
        municipality: 'Madrid',
        province: 'Madrid',
        municipioId: '1',
        latitude: 40.42,
        longitude: -3.71,
        schedule: '24H',
        country: Country.spain,
        prices: {FuelType.gasolina95: 1.500},
      ),
      GasStation(
        id: 'es3',
        name: 'Expensive ES',
        address: 'ES Addr 3',
        postalCode: '28003',
        locality: 'Madrid',
        municipality: 'Madrid',
        province: 'Madrid',
        municipioId: '1',
        latitude: 40.43,
        longitude: -3.72,
        schedule: '24H',
        country: Country.spain,
        prices: {FuelType.gasolina95: 1.600},
      ),
    ];

    final frenchStations = [
      GasStation(
        id: 'fr1',
        name: 'Cheap FR',
        address: 'FR Addr 1',
        postalCode: '75001',
        locality: 'Paris',
        municipality: 'Paris',
        province: 'Paris',
        municipioId: '75',
        latitude: 48.85,
        longitude: 2.35,
        schedule: '24H',
        country: Country.france,
        prices: {FuelType.gasolina95: 1.800},
      ),
      GasStation(
        id: 'fr2',
        name: 'Mid FR',
        address: 'FR Addr 2',
        postalCode: '75002',
        locality: 'Paris',
        municipality: 'Paris',
        province: 'Paris',
        municipioId: '75',
        latitude: 48.86,
        longitude: 2.36,
        schedule: '24H',
        country: Country.france,
        prices: {FuelType.gasolina95: 1.900},
      ),
      GasStation(
        id: 'fr3',
        name: 'Expensive FR',
        address: 'FR Addr 3',
        postalCode: '75003',
        locality: 'Paris',
        municipality: 'Paris',
        province: 'Paris',
        municipioId: '75',
        latitude: 48.87,
        longitude: 2.37,
        schedule: '24H',
        country: Country.france,
        prices: {FuelType.gasolina95: 2.000},
      ),
    ];

    test('Thresholds and categories are calculated independently per country', () {
      final provider = GasStationsProvider();
      provider.stations.clear();
      provider.stations.addAll([...spanishStations, ...frenchStations]);

      // Calculate per-country thresholds
      provider.updateLowHighThresholds();

      final lowEs = provider.getLowPriceThreshold(Country.spain);
      final highEs = provider.getHighPriceThreshold(Country.spain);
      final lowFr = provider.getLowPriceThreshold(Country.france);
      final highFr = provider.getHighPriceThreshold(Country.france);

      expect(lowEs, isNotNull);
      expect(highEs, isNotNull);
      expect(lowFr, isNotNull);
      expect(highFr, isNotNull);

      // Verify country thresholds reflect each country's price distribution
      expect(lowEs! < lowFr!, true);
      expect(highEs! < highFr!, true);

      // Cheap Spanish station should be low (or excellent), cheap French station low
      final categoryEsCheap = provider.getCategoryForStation(spanishStations[0]);
      final categoryEsExpensive = provider.getCategoryForStation(spanishStations[2]);
      final categoryFrCheap = provider.getCategoryForStation(frenchStations[0]);
      final categoryFrExpensive = provider.getCategoryForStation(frenchStations[2]);

      // Spanish cheap station must NOT be forced to medium/high just because France is loaded
      expect(
        categoryEsCheap == PriceCategory.low || categoryEsCheap == PriceCategory.excellent,
        true,
      );
      expect(categoryEsExpensive, PriceCategory.high);

      // French cheap station is low relative to French prices
      expect(
        categoryFrCheap == PriceCategory.low || categoryFrCheap == PriceCategory.excellent,
        true,
      );
      expect(categoryFrExpensive, PriceCategory.high);
    });
  });
}
