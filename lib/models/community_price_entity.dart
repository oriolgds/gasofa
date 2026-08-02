/// Isar entity for caching user-reported community prices.
library;

import 'package:isar_plus/isar_plus.dart';

part 'community_price_entity.g.dart';

@collection
class CommunityPriceEntity {
  int id = 0;

  @Index(unique: true)
  late String reportId; // "stationId_fuelType"

  @Index()
  late String stationId;

  late String countryCode;
  late String fuelType;
  late double price;
  late int likes;
  late bool isLikedByMe;
  late bool isVerified;
  late DateTime createdAt;
  late DateTime updatedAt;

  bool get isExpired {
    return DateTime.now().difference(createdAt).inDays >= 5;
  }
}
