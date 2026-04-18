import 'user_discount.dart';
import 'gas_station.dart';

class DiscountApplier {
  static double? applyDiscounts(
    GasStation station,
    double? originalPrice,
    List<UserDiscount> discounts,
  ) {
    if (originalPrice == null || discounts.isEmpty) return originalPrice;

    double maxDiscountAmount = 0.0;

    // Apply the highest eligible discount
    for (var discount in discounts) {
      if (_isEligible(station, discount)) {
        double currentDiscountAmount = 0.0;
        if (discount.isPercentage) {
          currentDiscountAmount = originalPrice * (discount.amount / 100);
        } else {
          currentDiscountAmount = discount.amount / 100.0;
        }

        if (currentDiscountAmount > maxDiscountAmount) {
          maxDiscountAmount = currentDiscountAmount;
        }
      }
    }

    return originalPrice - maxDiscountAmount;
  }

  // Version that accepts raw data for isolate compatibility
  static double? applyDiscountsRaw(
    GasStation station,
    double? originalPrice,
    List<Map<String, dynamic>> discounts,
  ) {
    if (originalPrice == null || discounts.isEmpty) return originalPrice;

    double maxDiscountAmount = 0.0;

    for (var discount in discounts) {
      if (_isEligibleRaw(station, discount)) {
        double currentDiscountAmount = 0.0;
        bool isPercentage = discount['isPercentage'] ?? false;
        double amount = discount['amount'] ?? 0.0;

        if (isPercentage) {
          currentDiscountAmount = originalPrice * (amount / 100);
        } else {
          currentDiscountAmount = amount / 100.0;
        }

        if (currentDiscountAmount > maxDiscountAmount) {
          maxDiscountAmount = currentDiscountAmount;
        }
      }
    }

    return originalPrice - maxDiscountAmount;
  }

  static bool _isEligible(GasStation station, UserDiscount discount) {
    // Check station-specific targeting first
    if (discount.stationIds.isNotEmpty &&
        !discount.stationIds.contains(station.id)) {
      return false;
    }

    if (discount.rules.isEmpty) return true;

    final operator = discount.rules.first.logicalOperator ?? 'AND';

    if (operator == 'AND') {
      for (var rule in discount.rules) {
        if (!_matchesRule(station, rule.target, rule.value)) return false;
      }
      return true;
    } else {
      for (var rule in discount.rules) {
        if (_matchesRule(station, rule.target, rule.value)) return true;
      }
      return false;
    }
  }

  static bool _isEligibleRaw(
    GasStation station,
    Map<String, dynamic> discount,
  ) {
    // Check station-specific targeting
    final stationIds = List<String>.from(discount['stationIds'] ?? []);
    if (stationIds.isNotEmpty && !stationIds.contains(station.id)) {
      return false;
    }

    List rules = discount['rules'] ?? [];
    if (rules.isEmpty) return true;

    final operator = rules.first['logicalOperator'] ?? 'AND';

    if (operator == 'AND') {
      for (var rule in rules) {
        if (!_matchesRule(station, rule['target'], rule['value'])) return false;
      }
      return true;
    } else {
      for (var rule in rules) {
        if (_matchesRule(station, rule['target'], rule['value'])) return true;
      }
      return false;
    }
  }

  static bool _matchesRule(
    GasStation station,
    String? targetRaw,
    String? valueRaw,
  ) {
    if (targetRaw == null || valueRaw == null || valueRaw.isEmpty) return true;

    final target = targetRaw.toLowerCase();
    final value = valueRaw.toLowerCase();

    if (target == 'brand') {
      return station.brand.toLowerCase() == value ||
          station.brand.toLowerCase().contains(value) ||
          station.name.toLowerCase().contains(value);
    } else if (target == 'name') {
      return station.name.toLowerCase().contains(value);
    } else if (target == 'location') {
      return station.locality.toLowerCase().contains(value) ||
          station.province.toLowerCase().contains(value);
    }

    return false;
  }
}
