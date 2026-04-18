import 'package:isar_community/isar.dart';

part 'user_discount.g.dart';

@collection
class UserDiscount {
  Id id = Isar.autoIncrement;

  String title;
  bool isPercentage; // true = percentage, false = cents (€)
  double amount;

  List<DiscountRule> rules;

  /// If non-empty, this discount only applies to the station IDs listed here.
  /// Empty = applies to all stations that match the rules.
  List<String> stationIds;

  /// Optional brand identifier (matches BrandEntity.brandId) used by the
  /// add/edit screen to show which brand was selected.
  String? brandId;

  bool isEnabled;

  int? colorIndex;

  UserDiscount({
    this.title = '',
    this.isPercentage = false,
    this.amount = 0.0,
    this.rules = const [],
    this.stationIds = const [],
    this.brandId,
    this.isEnabled = true,
    this.colorIndex,
  });
}

@embedded
class DiscountRule {
  String? target; // 'name', 'brand', 'location'
  String? value;
  String? logicalOperator; // 'AND', 'OR'

  DiscountRule({
    this.target,
    this.value,
    this.logicalOperator,
  });
}
