/// Loading shimmer effect widget
library;

import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import '../config/design_tokens.dart';

// ─── Shared shimmer colours ──────────────────────────────────────────────────

Color _baseColor(BuildContext context) {
  return Theme.of(context).colorScheme.surfaceContainerHigh;
}

Color _highlightColor(BuildContext context) {
  final theme = Theme.of(context);
  return theme.brightness == Brightness.dark
      ? theme.colorScheme.surfaceContainerHighest
      : theme.colorScheme.surfaceContainerLow;
}

// ─── Station card skeleton ────────────────────────────────────────────────────

class LoadingShimmer extends StatelessWidget {
  final int itemCount;

  const LoadingShimmer({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: itemCount,
      itemBuilder: (context, index) => ShimmerCard(index: index),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  final int index;
  final bool isInGrid;
  const ShimmerCard({super.key, this.index = 0, this.isInGrid = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Shimmer.fromColors(
      baseColor: _baseColor(context),
      highlightColor: _highlightColor(context),
      // Stagger the period slightly per card for a wave feel
      period: Duration(milliseconds: 1200 + index * 80),
      child: Container(
        margin: isInGrid
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(
                horizontal: AppDesign.screenPadding,
                vertical: 6,
              ),
        padding: AppDesign.cardPadding,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withAlpha(
                theme.brightness == Brightness.dark ? 25 : 8,
              ),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Logo placeholder
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
            ),
            const SizedBox(width: 14),

            // Text placeholders (middle, matches real card columns)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Station name
                  Container(
                    height: 14,
                    width: 130,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: AppDesign.rounded(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Locality / city
                  Container(
                    height: 11,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: AppDesign.rounded(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Distance + schedule row
                  Row(
                    children: [
                      Container(
                        height: 10,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: AppDesign.rounded(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 10,
                        width: 90,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: AppDesign.rounded(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Price badge placeholder (right)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  ),
                ),
                const SizedBox(height: 4),
                // Heart + chevron row placeholder
                Container(
                  width: 42,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: AppDesign.rounded(4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Filter / sort chip skeleton ─────────────────────────────────────────────

/// A row of shimmer pill placeholders that mimics the filter + sort chip bar.
class ShimmerChipRow extends StatelessWidget {
  const ShimmerChipRow({super.key});

  @override
  Widget build(BuildContext context) {
    // Widths that roughly match: Filters | │ | Price | Distance | Combined
    const chipWidths = [80.0, 68.0, 88.0, 92.0];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Shimmer.fromColors(
        baseColor: _baseColor(context),
        highlightColor: _highlightColor(context),
        child: Row(
          children: [
            for (int i = 0; i < chipWidths.length; i++) ...[
              if (i == 1) ...[
                // Separator placeholder
                const SizedBox(width: 8),
                Container(
                  width: 1,
                  height: 24,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                const SizedBox(width: 8),
              ] else
                const SizedBox(width: 8),
              _ShimmerChip(width: chipWidths[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShimmerChip extends StatelessWidget {
  final double width;
  const _ShimmerChip({required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 34,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
      ),
    );
  }
}
