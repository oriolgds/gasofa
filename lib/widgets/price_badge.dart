/// Price badge widget with color-coded indicator
library;

import 'package:material_ui/material_ui.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';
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

  /// Semantic price colors are kept for callers that use the badge palette.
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
        return AppColors.surfaceVariant.withValues(alpha: 0.15);
    }
  }

  /// Semantic price colors are kept for callers that use the badge palette.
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
        return AppColors.textSecondary;
    }
  }

  Color _backgroundColor(ColorScheme colorScheme) {
    if (category == PriceCategory.unknown) {
      return colorScheme.surfaceContainerHighest;
    }
    return backgroundColor;
  }

  Color _textColor(ColorScheme colorScheme) {
    if (category == PriceCategory.unknown) {
      return colorScheme.onSurfaceVariant;
    }
    return textColor;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = _backgroundColor(colorScheme);
    final foreground = _textColor(colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            price != null ? price!.toStringAsFixed(3) : '-',
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            priceUnit,
            style: TextStyle(
              color: foreground.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
