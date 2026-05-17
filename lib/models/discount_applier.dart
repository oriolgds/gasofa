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
      if (!discount.isEnabled) continue;

      if (_isEligible(station, discount)) {
        double currentDiscountAmount = 0.0;

        // Base amount from standard properties
        if (discount.isPercentage) {
          currentDiscountAmount += originalPrice * (discount.amount / 100.0);
        } else {
          currentDiscountAmount += discount.amount / 100.0;
        }

        // Additional amounts from hidden rules
        for (var rule in discount.rules) {
          if (rule.target == '_percent') {
            double? extraPct = double.tryParse(rule.value ?? '');
            if (extraPct != null) {
              currentDiscountAmount += originalPrice * (extraPct / 100.0);
            }
          } else if (rule.target == '_cents') {
            double? extraCts = double.tryParse(rule.value ?? '');
            if (extraCts != null) {
              currentDiscountAmount += extraCts / 100.0;
            }
          }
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
      bool isEnabled = discount['isEnabled'] ?? true;
      if (!isEnabled) continue;

      if (_isEligibleRaw(station, discount)) {
        double currentDiscountAmount = 0.0;
        bool isPercentage = discount['isPercentage'] ?? false;
        double amount = discount['amount'] ?? 0.0;

        // Base amount
        if (isPercentage) {
          currentDiscountAmount += originalPrice * (amount / 100.0);
        } else {
          currentDiscountAmount += amount / 100.0;
        }

        // Additional amounts from hidden rules
        double extraPercent = discount['extraPercent'] ?? 0.0;
        double extraCents = discount['extraCents'] ?? 0.0;

        currentDiscountAmount += originalPrice * (extraPercent / 100.0);
        currentDiscountAmount += extraCents / 100.0;

        if (currentDiscountAmount > maxDiscountAmount) {
          maxDiscountAmount = currentDiscountAmount;
        }
      }
    }

    return originalPrice - maxDiscountAmount;
  }

  static bool _isEligible(GasStation station, UserDiscount discount) {
    // Check station-specific targeting first
    if (discount.stationIds.isNotEmpty) {
      return discount.stationIds.contains(station.id);
    }

    if (discount.rules.isEmpty) return true;

    final visibleRules = discount.rules
        .where((r) => r.target != null && !r.target!.startsWith('_'))
        .toList();
    if (visibleRules.isEmpty) return true;

    final firstVisible = discount.rules.firstWhere(
      (r) => r.target != null && !r.target!.startsWith('_'),
      orElse: () => DiscountRule(logicalOperator: 'AND'),
    );
    final operator = firstVisible.logicalOperator ?? 'AND';

    if (operator == 'AND') {
      for (var rule in visibleRules) {
        if (!_matchesRule(station, rule.target, rule.value)) return false;
      }
      return true;
    } else {
      for (var rule in visibleRules) {
        if (_matchesRule(station, rule.target, rule.value)) return true;
      }
      return false;
    }
  }

  static bool _isEligibleRaw(
    GasStation station,
    Map<String, dynamic> discount,
  ) {
    // Check station-specific targeting using preprocessed Set if available
    final stationIdsSet = discount['stationIdsSet'] as Set<String>?;
    if (stationIdsSet != null) {
      if (stationIdsSet.isNotEmpty) {
        return stationIdsSet.contains(station.id);
      }
    } else {
      final stationIds = List<String>.from(discount['stationIds'] ?? []);
      if (stationIds.isNotEmpty) {
        return stationIds.contains(station.id);
      }
    }

    List visibleRules = discount['rules'] ?? [];
    if (visibleRules.isEmpty) return true;

    final operator = visibleRules.first['logicalOperator'] ?? 'AND';

    if (operator == 'AND') {
      for (var rule in visibleRules) {
        if (!_matchesRule(station, rule['target'], rule['value'])) return false;
      }
      return true;
    } else {
      for (var rule in visibleRules) {
        if (_matchesRule(station, rule['target'], rule['value'])) return true;
      }
      return false;
    }
  }

  static bool _matchesRule(GasStation station, String? target, String? value) {
    if (target == null || value == null || value.isEmpty) return true;

    final String lTarget = target.toLowerCase();
    final String lValue = value.toLowerCase();

    if (lTarget == 'brand') {
      final sBrand = station.brand.toLowerCase();
      return sBrand == lValue ||
          sBrand.contains(lValue) ||
          station.name.toLowerCase().contains(lValue);
    } else if (lTarget == 'name') {
      return station.name.toLowerCase().contains(lValue);
    } else if (lTarget == 'location') {
      return station.locality.toLowerCase().contains(lValue) ||
          station.province.toLowerCase().contains(lValue);
    } else if (lTarget == 'country') {
      return station.country.code.toLowerCase() == lValue;
    }

    return false;
  }
}
