/// Price badge widget with color-coded indicator
library;

import 'package:material_ui/material_ui.dart';
import '../config/constants.dart';
import '../providers/gas_stations_provider.dart';

class PriceBadge extends StatelessWidget {
  final double? price;
  final PriceCategory category;
  final String priceUnit;

  const PriceBadge({
    super.key,
    required this.price,
    required this.category,
    this.priceUnit = '€/L',
  });

  Color get backgroundColor {
    switch (category) {
      case PriceCategory.excellent:
        return AppColors.priceExcellent.withValues(alpha: 0.15);
      case PriceCategory.low:
        return AppColors.priceGood.withValues(alpha: 0.15);
      case PriceCategory.medium:
        return AppColors.priceMedium.withValues(alpha: 0.15);
      case PriceCategory.high:
        return AppColors.priceHigh.withValues(alpha: 0.15);
      case PriceCategory.unknown:
        return Colors.grey.withValues(alpha: 0.15);
    }
  }

  Color get textColor {
    switch (category) {
      case PriceCategory.excellent:
        return AppColors.priceExcellent;
      case PriceCategory.low:
        return AppColors.priceGood;
      case PriceCategory.medium:
        return AppColors.priceMedium;
      case PriceCategory.high:
        return AppColors.priceHigh;
      case PriceCategory.unknown:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            price != null ? price!.toStringAsFixed(3) : '-',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            priceUnit,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
