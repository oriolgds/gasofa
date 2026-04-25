import 'package:isar_community/isar.dart';

part 'french_name_entity.g.dart';

/// Caches the station names and brands for the France API
@collection
class FrenchNameEntity {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String stationId;

  late String name;
  late String brand;
}

/// Caches the metadata for the French names
@collection
class FrenchNameMetadataEntity {
  Id id = Isar.autoIncrement;
  
  late DateTime lastUpdated;
}
