import 'package:isar_plus/isar_plus.dart';

part 'french_name_entity.g.dart';

/// Caches the station names and brands for the France API
@collection
class FrenchNameEntity {
  int id = 0;

  @Index(unique: true)
  late String stationId;

  late String name;
  late String brand;
}

/// Caches the metadata for the French names
@collection
class FrenchNameMetadataEntity {
  int id = 0;

  late DateTime lastUpdated;
}
