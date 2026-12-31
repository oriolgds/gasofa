/// Price tag shown on station cards.
///
/// Each station gets its own shade on a gradient between the system secondary
/// container color (cheapest) and the on-secondary-container tone (most
/// expensive), spanning the full tonal range of the secondary palette so the
/// cheapest and most expensive tags are easy to tell apart. The position is
/// based on the discounted price, and the text color is picked for contrast
/// against each shade. When [isDiscounted] is true, the tag uses the discount
/// colors and shows the original price struck through.
library;

import 'package:material_ui/material_ui.dart';

import '../config/design_tokens.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Color _pickContrastingText(Color background, Color darkText, Color lightText) {
  return _contrastRatio(background, lightText) >=
          _contrastRatio(background, darkText)
      ? lightText
      : darkText;
}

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
        : Color.lerp(
            colorScheme.secondaryContainer,
            colorScheme.onSecondaryContainer,
            t,
          )!;
    final priceBorderColor = t == null
        ? colorScheme.outlineVariant
        : priceBackgroundColor;
    final priceTextColor = t == null
        ? colorScheme.onSurfaceVariant
        : _pickContrastingText(
            priceBackgroundColor,
            colorScheme.onSecondaryContainer,
            colorScheme.onSecondary,
          );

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
