/// Price tag shown on station cards.
///
/// Each station gets its own color on a gradient between the system primary
/// color (cheapest) and the secondary color (most expensive), positioned by
/// its discounted price within its country's price range. When [isDiscounted]
/// is true, the tag uses the discount colors and shows the original price
/// struck through.
library;

import 'package:material_ui/material_ui.dart';

import '../config/design_tokens.dart';

class PriceTag extends StatelessWidget {
  final double? originalPrice;
  final double? discountedPrice;
  final bool isDiscounted;

  /// Position of the station's discounted price within its country's price
  /// range: 0 = cheapest, 1 = most expensive. Null when unknown.
  final double? gradientPosition;
  final String priceUnit;

  const PriceTag({
    super.key,
    required this.originalPrice,
    required this.discountedPrice,
    required this.isDiscounted,
    required this.gradientPosition,
    required this.priceUnit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final originalPrice = this.originalPrice;
    final displayPrice = isDiscounted ? discountedPrice : originalPrice;
    final t = gradientPosition;

    final priceBackgroundColor = t == null
        ? colorScheme.surfaceContainerHighest
        : Color.lerp(colorScheme.primary, colorScheme.secondary, t)!;
    final priceTextColor = t == null
        ? colorScheme.onSurfaceVariant
        : Color.lerp(colorScheme.onPrimary, colorScheme.onSecondary, t)!;
    final priceBorderColor = t == null
        ? colorScheme.outlineVariant
        : priceBackgroundColor;

    final backgroundColor = isDiscounted
        ? colorScheme.primaryContainer
        : priceBackgroundColor;
    final borderColor = isDiscounted
        ? colorScheme.primary
        : priceBorderColor;
    final textColor = isDiscounted
        ? colorScheme.onPrimaryContainer
        : priceTextColor;

    return AnimatedContainer(
      duration: AppDesign.shortAnimation,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDesign.rounded(AppDesign.controlRadius),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isDiscounted && originalPrice != null)
            Text(
              originalPrice.toStringAsFixed(3),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          Text(
            displayPrice?.toStringAsFixed(3) ?? '-',
            style: theme.textTheme.titleMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            priceUnit,
            style: theme.textTheme.labelSmall?.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
