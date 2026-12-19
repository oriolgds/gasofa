import 'package:isar_plus/isar_plus.dart';

part 'brand_entity.g.dart';

/// Represents a gas station brand and keywords for matching station names.
/// The legacy logoUrl field is retained only for Isar schema compatibility.
@collection
class BrandEntity {
  int id = 0;

  @Index(unique: true)
  late String brandId;

  /// Legacy cached logo URL; station logos come from Geoportal.
  late String logoUrl = '';

  /// A list of uppercase keywords to identify this brand from a station name
  late List<String> keywords;

  /// A list of ISO country codes where this brand is available
  late List<String> countries;
}
