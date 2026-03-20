import 'package:isar/isar.dart';

part 'brand_cache_entity.g.dart';

/// Stores the raw JSON string of the brands manifest so logos are available
/// immediately on the next app launch without waiting for a network request.
@collection
class BrandCacheEntity {
  Id id = 1; // Single-row singleton — always id=1

  /// The full JSON string returned by the brands API
  late String rawJson;

  /// When this cache was last written (Unix ms)
  late int cachedAtMs;
}
