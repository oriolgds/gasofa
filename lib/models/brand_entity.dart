import 'package:isar_plus/isar_plus.dart';

part 'brand_entity.g.dart';

/// Represents a gas station brand with its fully resolved logo URL
/// and keywords for matching against station names.
@collection
class BrandEntity {
  int id = 0;

  @Index(unique: true)
  late String brandId;

  /// The fully resolved URL to downlaod the logo image
  late String logoUrl;

  /// A list of uppercase keywords to identify this brand from a station name
  late List<String> keywords;

  /// A list of ISO country codes where this brand is available
  late List<String> countries;
}
