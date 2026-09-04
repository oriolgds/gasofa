import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/models/country.dart';
import 'package:gasofa/models/fuel_type.dart';
import 'package:gasofa/models/gas_station.dart';
import 'package:gasofa/models/historical_price_entry.dart';
import 'package:gasofa/services/adapters/andorra_adapter.dart';
import 'package:gasofa/services/price_history_service.dart';

void main() {
  group('Country.andorra definition & geo detection', () {
    test('Andorra properties are correctly configured', () {
      const andorra = Country.andorra;
      expect(andorra.code, 'AD');
      expect(andorra.flag, '🇦🇩');
      expect(andorra.displayNameKey, 'country_andorra');
      expect(andorra.currencySymbol, '€');
      expect(andorra.priceUnit, '€/L');
      expect(andorra.usesRegionalLoading, false);
      expect(Country.fromCode('AD'), Country.andorra);
      expect(Country.fromCode('ad'), Country.andorra);
    });

    test('Andorra bounds and containsPoint correctly identify points in Andorra', () {
      // Andorra la Vella
      expect(Country.andorra.containsPoint(42.5063, 1.5218), true);
      // Escaldes-Engordany
      expect(Country.andorra.containsPoint(42.5088, 1.5347), true);
      // Pas de la Casa
      expect(Country.andorra.containsPoint(42.5428, 1.7336), true);

      // Madrid (Spain)
      expect(Country.andorra.containsPoint(40.4168, -3.7038), false);
      // Paris (France)
      expect(Country.andorra.containsPoint(48.8566, 2.3522), false);
    });

    test('fromCoordinates prefers Country.andorra over Spain and France when point is in Andorra', () {
      // Points inside Andorra
      final countryAndorra = Country.fromCoordinates(42.5063, 1.5218);
      expect(countryAndorra, Country.andorra);

      final countryCanillo = Country.fromCoordinates(42.5667, 1.5975);
      expect(countryCanillo, Country.andorra);

      // Point in Spain (Barcelona)
      final countryBarcelona = Country.fromCoordinates(41.3879, 2.1699);
      expect(countryBarcelona, Country.spain);

      // Point in France (Toulouse)
      final countryToulouse = Country.fromCoordinates(43.6047, 1.4442);
      expect(countryToulouse, Country.france);
    });
  });

  group('FuelType.gasoilCalefaccio', () {
    test('gasoilCalefaccio is defined and mapped correctly', () {
      expect(FuelType.gasoilCalefaccio.displayNameKey, 'fuel_name_gasoil_calefaccio');
      expect(FuelType.values.contains(FuelType.gasoilCalefaccio), true);
    });

    test('HistoricalPriceEntry correctly stores and returns gasoilCalefaccio', () {
      final entry = HistoricalPriceEntry(
        date: DateTime(2026, 9, 4),
        g95: 1.60,
        diesel: 1.50,
        gasoilCalefaccio: 1.25,
      );

      expect(entry.getPrice(FuelType.gasolina95), 1.60);
      expect(entry.getPrice(FuelType.dieselA), 1.50);
      expect(entry.getPrice(FuelType.gasoilCalefaccio), 1.25);
      expect(entry.getPrice(FuelType.dieselPremium), null);
    });

    test('PriceHistoryService.appendCurrentPrice includes gasoilCalefaccio', () {
      final station = GasStation(
        id: 'AD-53',
        name: 'Arap BP VI',
        address: 'Ctra. General 2, Incles',
        postalCode: '',
        locality: 'Canillo',
        municipality: 'Canillo',
        province: 'Canillo',
        municipioId: '',
        latitude: 42.58,
        longitude: 1.65,
        schedule: '',
        prices: {
          FuelType.gasolina95: 1.616,
          FuelType.dieselA: 1.626,
          FuelType.gasoilCalefaccio: 1.446,
        },
        country: Country.andorra,
      );

      final service = PriceHistoryService();
      final updated = service.appendCurrentPrice([], station);

      expect(updated.isNotEmpty, true);
      expect(updated.last.getPrice(FuelType.gasoilCalefaccio), 1.446);
      expect(updated.last.getPrice(FuelType.gasolina95), 1.616);
    });
  });

  group('AndorraAdapter parsing & logic', () {
    test('mapProductIdToFuelType maps all official Andorra fuel product IDs', () {
      expect(AndorraAdapter.mapProductIdToFuelType(4), FuelType.gasolina95);
      expect(AndorraAdapter.mapProductIdToFuelType(5), FuelType.gasolina98);
      expect(AndorraAdapter.mapProductIdToFuelType(6), FuelType.dieselA);
      expect(AndorraAdapter.mapProductIdToFuelType(8), FuelType.dieselPremium);
      expect(AndorraAdapter.mapProductIdToFuelType(7), FuelType.gasoilCalefaccio);
      expect(AndorraAdapter.mapProductIdToFuelType(10), FuelType.gasoilCalefaccio);
      expect(AndorraAdapter.mapProductIdToFuelType(11), FuelType.glp);
      expect(AndorraAdapter.mapProductIdToFuelType(999), null);
    });

    test('parseFeatureServerJson aggregates fuels and computes centroid coordinates', () {
      final mockJson = {
        'features': [
          {
            'attributes': {
              'idIPE': 67,
              'NOM': 'BP Sant Marc II',
              'Marca_importador': 'BP',
              'Parroquia': 'Sant Julià de Lòria',
              'idProducte': 6,
              'Tipus_carburant': 'Gasoil de locomoció',
              'PREU': 1.598,
              'DataInici': 1788255000000,
            },
            'geometry': {
              'rings': [
                [
                  [1.4870, 42.4580],
                  [1.4880, 42.4580],
                  [1.4880, 42.4590],
                  [1.4870, 42.4590],
                ]
              ]
            }
          },
          {
            'attributes': {
              'idIPE': 67,
              'NOM': 'BP Sant Marc II',
              'Marca_importador': 'BP',
              'Parroquia': 'Sant Julià de Lòria',
              'idProducte': 4,
              'Tipus_carburant': 'Gasolina sense plom 95 octans',
              'PREU': 1.568,
              'DataInici': 1788255000000,
            },
            'geometry': {
              'rings': [
                [
                  [1.4870, 42.4580],
                  [1.4880, 42.4580],
                  [1.4880, 42.4590],
                  [1.4870, 42.4590],
                ]
              ]
            }
          },
          {
            'attributes': {
              'idIPE': 67,
              'NOM': 'BP Sant Marc II',
              'Marca_importador': 'BP',
              'Parroquia': 'Sant Julià de Lòria',
              'idProducte': 7,
              'Tipus_carburant': 'Gasoil de calefacció domicili',
              'PREU': 1.418,
              'DataInici': 1788255000000,
            },
            'geometry': null,
          },
          {
            'attributes': {
              'idIPE': 53,
              'NOM': 'Arap BP VI',
              'Marca_importador': 'BP',
              'Parroquia': 'Canillo',
              'idProducte': 4,
              'Tipus_carburant': 'Gasolina sense plom 95 octans',
              'PREU': 1.600,
              'DataInici': 1788255000000,
            },
            'geometry': {
              'rings': [
                [
                  [1.5850, 42.5330],
                  [1.5860, 42.5340],
                ]
              ]
            }
          }
        ]
      };

      final stations = AndorraAdapter.parseFeatureServerJson(mockJson);

      expect(stations.length, 2);

      final station67 = stations.firstWhere((s) => s.id == 'AD-67');
      expect(station67.name, 'BP Sant Marc II');
      expect(station67.name.startsWith('BP'), isTrue);
      expect(station67.locality, 'Sant Julià de Lòria');
      expect(station67.country, Country.andorra);
      // Centroid: (42.4580 + 42.4580 + 42.4590 + 42.4590) / 4 = 42.4585
      // Centroid: (1.4870 + 1.4880 + 1.4880 + 1.4870) / 4 = 1.4875
      expect(station67.latitude, closeTo(42.4585, 0.0001));
      expect(station67.longitude, closeTo(1.4875, 0.0001));
      expect(station67.prices[FuelType.dieselA], 1.598);
      expect(station67.prices[FuelType.gasolina95], 1.568);
      expect(station67.prices[FuelType.gasoilCalefaccio], 1.418);

      final station53 = stations.firstWhere((s) => s.id == 'AD-53');
      expect(station53.name, 'Arap BP VI');
      expect(station53.locality, 'Canillo');
      expect(station53.country, Country.andorra);
      expect(station53.prices[FuelType.gasolina95], 1.600);
    });
  });
}
