import 'package:isar_community/isar.dart';

part 'user_discount.g.dart';

@collection
class UserDiscount {
  Id id = Isar.autoIncrement;

  String title;
  bool isPercentage; // true = percentage, false = cents (€)
  double amount;

  List<DiscountRule> rules;

  UserDiscount({
    this.title = '',
    this.isPercentage = false,
    this.amount = 0.0,
    this.rules = const [],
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
