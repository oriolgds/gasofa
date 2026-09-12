import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/models/country.dart';
import 'package:gasofa/services/province_lookup_service.dart';

void main() {
  group('Country.landNeighbors', () {
    test('defines correct land border neighbors for each country', () {
      expect(Country.spain.landNeighbors, containsAll([
        Country.andorra,
        Country.portugal,
        Country.france,
      ]));
      expect(Country.spain.landNeighbors.length, 3);

      expect(Country.france.landNeighbors, containsAll([
        Country.andorra,
        Country.spain,
        Country.italy,
      ]));
      expect(Country.france.landNeighbors.length, 3);

      expect(Country.andorra.landNeighbors, containsAll([
        Country.spain,
        Country.france,
      ]));
      expect(Country.andorra.landNeighbors.length, 2);

      expect(Country.portugal.landNeighbors, [Country.spain]);
      expect(Country.italy.landNeighbors, [Country.france]);
      expect(Country.uk.landNeighbors, isEmpty);
    });
  });

  group('Country.distanceToBoundingBoxKm', () {
    test('returns 0.0 for points inside the country bounding box', () {
      // Point in Andorra la Vella
      expect(Country.andorra.distanceToBoundingBoxKm(42.5063, 1.5218), 0.0);
      // Point in Pas de la Casa (Andorra)
      expect(Country.andorra.distanceToBoundingBoxKm(42.5428, 1.7336), 0.0);
    });

    test('correctly calculates small distance (< 35km) to Andorra from French border towns', () {
      // L'Hospitalet-près-l'Andorre (France) - right on the border
      final distHospitalet = Country.andorra.distanceToBoundingBoxKm(42.58, 1.83);
      expect(distHospitalet, lessThan(10.0));
      expect(distHospitalet, greaterThan(0.0));

      // Ax-les-Thermes (France)
      final distAx = Country.andorra.distanceToBoundingBoxKm(42.72, 1.83);
      expect(distAx, lessThan(20.0));

      // Porté-Puymorens (France)
      final distPorte = Country.andorra.distanceToBoundingBoxKm(42.548, 1.831);
      expect(distPorte, lessThan(10.0));

      // Foix (France)
      final distFoix = Country.andorra.distanceToBoundingBoxKm(42.96, 1.60);
      expect(distFoix, lessThan(40.0));
      expect(distFoix, greaterThan(25.0));
    });

    test('correctly calculates small distance (< 35km) to Andorra from Spanish border towns', () {
      // La Seu d'Urgell (Spain)
      final distSeu = Country.andorra.distanceToBoundingBoxKm(42.36, 1.46);
      expect(distSeu, lessThan(15.0));
      expect(distSeu, greaterThan(0.0));

      // Puigcerdà (Spain)
      final distPuigcerda = Country.andorra.distanceToBoundingBoxKm(42.43, 1.93);
      expect(distPuigcerda, lessThan(20.0));
      expect(distPuigcerda, greaterThan(5.0));
    });

    test('returns large distances (> 100km) to Andorra for non-border cities', () {
      // Paris (France)
      final distParis = Country.andorra.distanceToBoundingBoxKm(48.8566, 2.3522);
      expect(distParis, greaterThan(650.0));

      // Toulouse center (France)
      final distToulouse = Country.andorra.distanceToBoundingBoxKm(43.6047, 1.4442);
      expect(distToulouse, greaterThan(90.0));

      // Barcelona (Spain)
      final distBarcelona = Country.andorra.distanceToBoundingBoxKm(41.3879, 2.1699);
      expect(distBarcelona, greaterThan(90.0));

      // Madrid (Spain)
      final distMadrid = Country.andorra.distanceToBoundingBoxKm(40.4168, -3.7038);
      expect(distMadrid, greaterThan(400.0));
    });

    test('correctly detects distance to Portugal from Spanish border', () {
      // Badajoz (Spain) - directly on Portugal border
      final distBadajoz = Country.portugal.distanceToBoundingBoxKm(38.88, -6.97);
      expect(distBadajoz, lessThan(10.0));

      // Madrid (Spain) - far from Portugal
      final distMadrid = Country.portugal.distanceToBoundingBoxKm(40.4168, -3.7038);
      expect(distMadrid, greaterThan(150.0));
    });
  });

  group('ProvinceLookupService.getBorderProvincesWithinRadius', () {
    final lookup = ProvinceLookupService();

    test('identifies adjacent Spanish provinces from French border', () {
      // Hendaye (France border with Gipuzkoa / Basque Country)
      final provincesHendaye = lookup.getBorderProvincesWithinRadius(
        43.36,
        -1.77,
        40.0,
        Country.france,
      );
      expect(provincesHendaye, contains('20')); // Gipuzkoa

      // Ax-les-Thermes (France border with Lleida / Girona)
      final provincesAx = lookup.getBorderProvincesWithinRadius(
        42.72,
        1.83,
        40.0,
        Country.france,
      );
      expect(provincesAx, anyOf(contains('25'), contains('17'))); // Lleida or Girona
    });

    test('identifies adjacent Spanish provinces from Portuguese border', () {
      // Elvas (Portugal, near Badajoz)
      final provincesElvas = lookup.getBorderProvincesWithinRadius(
        38.88,
        -7.16,
        35.0,
        Country.portugal,
      );
      expect(provincesElvas, contains('06')); // Badajoz
    });

    test('returns empty list for distant non-border locations', () {
      // Paris, France
      final provincesParis = lookup.getBorderProvincesWithinRadius(
        48.8566,
        2.3522,
        40.0,
        Country.france,
      );
      expect(provincesParis, isEmpty);

      // Lisbon, Portugal
      final provincesLisbon = lookup.getBorderProvincesWithinRadius(
        38.7223,
        -9.1393,
        40.0,
        Country.portugal,
      );
      expect(provincesLisbon, isEmpty);
    });
  });
}
