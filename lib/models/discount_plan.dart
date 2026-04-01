import 'package:isar_community/isar.dart';

part 'discount_plan.g.dart';

@collection
class DiscountPlan {
  Id id = Isar.autoIncrement;

  final String operatorName;
  final String planName;
  final String description;
  final String validDate;
  final double discountAmount;
  final String discountType;
  final String targetAudience;

  DiscountPlan({
    required this.operatorName,
    required this.planName,
    required this.description,
    required this.validDate,
    required this.discountAmount,
    required this.discountType,
    required this.targetAudience,
  });

  factory DiscountPlan.fromCsvRow(List<String> row) {
    return DiscountPlan(
      operatorName: _cleanString(row[0]),
      planName: _cleanString(row[1]),
      description: _cleanString(row[2]),
      validDate: _cleanString(row[3]),
      discountAmount: double.tryParse(row[4].replaceAll(',', '.')) ?? 0.0,
      discountType: _cleanString(row[5]),
      targetAudience: _cleanString(row[6]),
    );
  }

  static String _cleanString(String input) {
    return input.replaceAll('"', '').trim();
  }
}
