import 'package:gasofa/models/country.dart';
import 'package:gasofa/services/province_lookup_service.dart';

void main() {
  print('Running cross-border verification...');

  // 1. Land neighbors
  assert(Country.spain.landNeighbors.contains(Country.andorra), 'Spain should neighbor Andorra');
  assert(Country.spain.landNeighbors.contains(Country.portugal), 'Spain should neighbor Portugal');
  assert(Country.spain.landNeighbors.contains(Country.france), 'Spain should neighbor France');
  assert(Country.spain.landNeighbors.length == 3);

  assert(Country.france.landNeighbors.contains(Country.andorra), 'France should neighbor Andorra');
  assert(Country.france.landNeighbors.contains(Country.spain), 'France should neighbor Spain');
  assert(Country.france.landNeighbors.contains(Country.italy), 'France should neighbor Italy');
  assert(Country.france.landNeighbors.length == 3);

  assert(Country.andorra.landNeighbors.contains(Country.spain), 'Andorra should neighbor Spain');
  assert(Country.andorra.landNeighbors.contains(Country.france), 'Andorra should neighbor France');
  assert(Country.andorra.landNeighbors.length == 2);

  assert(Country.portugal.landNeighbors.contains(Country.spain));
  assert(Country.italy.landNeighbors.contains(Country.france));
  assert(Country.uk.landNeighbors.isEmpty);
  print('✓ Land neighbors verified');

  // 2. Distance to Andorra bounding box
  // Inside Andorra
  assert(Country.andorra.distanceToBoundingBoxKm(42.5063, 1.5218) == 0.0);
  assert(Country.andorra.distanceToBoundingBoxKm(42.5428, 1.7336) == 0.0);

  // French border towns (< 35km)
  final distHospitalet = Country.andorra.distanceToBoundingBoxKm(42.58, 1.83);
  assert(distHospitalet > 0 && distHospitalet < 10.0, 'Hospitalet dist: $distHospitalet');

  final distAx = Country.andorra.distanceToBoundingBoxKm(42.72, 1.83);
  assert(distAx > 0 && distAx < 20.0, 'Ax-les-Thermes dist: $distAx');

  final distPorte = Country.andorra.distanceToBoundingBoxKm(42.548, 1.831);
  assert(distPorte > 0 && distPorte < 10.0, 'Porte dist: $distPorte');

  final distFoix = Country.andorra.distanceToBoundingBoxKm(42.96, 1.60);
  assert(distFoix > 25.0 && distFoix < 40.0, 'Foix dist: $distFoix');

  // Spanish border towns (< 35km)
  final distSeu = Country.andorra.distanceToBoundingBoxKm(42.36, 1.46);
  assert(distSeu > 0 && distSeu < 15.0, 'La Seu dist: $distSeu');

  final distPuigcerda = Country.andorra.distanceToBoundingBoxKm(42.43, 1.93);
  assert(distPuigcerda > 5.0 && distPuigcerda < 20.0, 'Puigcerda dist: $distPuigcerda');

  // Distant cities (> 90km)
  assert(Country.andorra.distanceToBoundingBoxKm(48.8566, 2.3522) > 650.0); // Paris
  assert(Country.andorra.distanceToBoundingBoxKm(43.6047, 1.4442) > 90.0);  // Toulouse
  assert(Country.andorra.distanceToBoundingBoxKm(41.3879, 2.1699) > 90.0);  // Barcelona
  assert(Country.andorra.distanceToBoundingBoxKm(40.4168, -3.7038) > 400.0); // Madrid
  print('✓ Distance calculations to Andorra bounding box verified');

  // 3. Distance to Portugal
  final distBadajoz = Country.portugal.distanceToBoundingBoxKm(38.88, -6.97);
  assert(distBadajoz < 10.0, 'Badajoz dist to PT: $distBadajoz');
  assert(Country.portugal.distanceToBoundingBoxKm(40.4168, -3.7038) > 150.0); // Madrid
  print('✓ Distance calculations to Portugal bounding box verified');

  // 4. ProvinceLookupService.getBorderProvincesWithinRadius
  final lookup = ProvinceLookupService();

  // From France
  final provincesHendaye = lookup.getBorderProvincesWithinRadius(43.36, -1.77, 40.0, Country.france);
  assert(provincesHendaye.contains('20'), 'Hendaye should find Gipuzkoa (20): $provincesHendaye');

  final provincesAx = lookup.getBorderProvincesWithinRadius(42.72, 1.83, 40.0, Country.france);
  assert(provincesAx.contains('25') || provincesAx.contains('17'), 'Ax should find Lleida/Girona: $provincesAx');

  // From Portugal
  final provincesElvas = lookup.getBorderProvincesWithinRadius(38.88, -7.16, 35.0, Country.portugal);
  assert(provincesElvas.contains('06'), 'Elvas should find Badajoz (06): $provincesElvas');

  // Far away
  final provincesParis = lookup.getBorderProvincesWithinRadius(48.8566, 2.3522, 40.0, Country.france);
  assert(provincesParis.isEmpty, 'Paris should find 0 provinces: $provincesParis');

  final provincesLisbon = lookup.getBorderProvincesWithinRadius(38.7223, -9.1393, 40.0, Country.portugal);
  assert(provincesLisbon.isEmpty, 'Lisbon should find 0 provinces: $provincesLisbon');

  print('✓ Border provinces lookup verified');
  print('\nALL CROSS-BORDER CHECKS PASSED SUCCESSFULLY! 🎉');
}
