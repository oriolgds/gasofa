/// Loading shimmer effect widget
library;

import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import '../config/design_tokens.dart';
import 'app_ui.dart';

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

class ShimmerCard extends StatefulWidget {
  final int index;
  final bool isInGrid;

  const ShimmerCard({super.key, this.index = 0, this.isInGrid = false});

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Duration get _duration =>
      Duration(milliseconds: 1200 + (widget.index % 4) * 120);

  double get _initialPhase => (0.12 + widget.index * 0.17) % 1.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration)
      ..value = _initialPhase
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant ShimmerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _controller.duration = _duration;
      _controller.value = _initialPhase;
    }
  }

  double _progress([double offset = 0]) => (_controller.value + offset) % 1.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final baseColor = _baseColor(context);
        final highlightColor = _highlightColor(context);
        final seed = widget.index % 4;

        // Keep the real card's proportions while varying the placeholder text.
        final nameFactors = [0.72, 0.58, 0.84, 0.66];
        final localityFactors = [0.48, 0.62, 0.42, 0.55];
        final priceTextWidths = [52.0, 46.0, 58.0, 50.0];

        return Padding(
          padding: widget.isInGrid
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(
                  horizontal: AppDesign.screenPadding,
                  vertical: 6,
                ),
          child: CustomPaint(
            foregroundPainter: _SkeletonBorderPainter(
              progress: _progress(0.05),
              radius: AppDesign.cardRadius,
              shineColor: colorScheme.primary.withAlpha(
                theme.brightness == Brightness.dark ? 200 : 140,
              ),
            ),
            child: AppCard(
              padding: EdgeInsets.all(widget.isInGrid ? 14 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                    ),
                    child: _SkeletonBox(
                      width: 40,
                      height: 40,
                      radius: 8,
                      progress: _progress(),
                      baseColor: baseColor,
                      highlightColor: highlightColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final availableWidth = constraints.maxWidth;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _SkeletonBox(
                              width: availableWidth * nameFactors[seed],
                              height: 24,
                              radius: 6,
                              progress: _progress(0.08),
                              baseColor: baseColor,
                              highlightColor: highlightColor,
                            ),
                            const SizedBox(height: 4),
                            _SkeletonBox(
                              width: availableWidth * localityFactors[seed],
                              height: 16,
                              radius: 4,
                              progress: _progress(0.16),
                              baseColor: baseColor,
                              highlightColor: highlightColor,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SkeletonBox(
                                  width: 15,
                                  height: 15,
                                  radius: 4,
                                  progress: _progress(0.24),
                                  baseColor: baseColor,
                                  highlightColor: highlightColor,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _SkeletonBox(
                                    height: 16,
                                    radius: 4,
                                    progress: _progress(0.32),
                                    baseColor: baseColor,
                                    highlightColor: highlightColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  _SkeletonPriceTag(
                    priceWidth: priceTextWidths[seed],
                    progress: _progress(0.12),
                    baseColor: baseColor,
                    highlightColor: highlightColor,
                    backgroundColor: colorScheme.surfaceContainerHighest
                        .withAlpha(70),
                    borderColor: colorScheme.outlineVariant.withAlpha(90),
                  ),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: _SkeletonBox(
                        width: 22,
                        height: 22,
                        radius: 11,
                        progress: _progress(0.28),
                        baseColor: baseColor,
                        highlightColor: highlightColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SkeletonPriceTag extends StatelessWidget {
  final double priceWidth;
  final double progress;
  final Color baseColor;
  final Color highlightColor;
  final Color backgroundColor;
  final Color borderColor;

  const _SkeletonPriceTag({
    required this.priceWidth,
    required this.progress,
    required this.baseColor,
    required this.highlightColor,
    required this.backgroundColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          _SkeletonBox(
            width: priceWidth,
            height: 24,
            radius: 4,
            progress: progress,
            baseColor: baseColor,
            highlightColor: highlightColor,
          ),
          _SkeletonBox(
            width: 32,
            height: 16,
            radius: 4,
            progress: (progress + 0.08) % 1.0,
            baseColor: baseColor,
            highlightColor: highlightColor,
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final double progress;
  final Color baseColor;
  final Color highlightColor;

  const _SkeletonBox({
    this.width,
    required this.height,
    required this.radius,
    required this.progress,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-2.5 + progress * 3, 0),
          end: Alignment(-0.5 + progress * 3, 0),
          colors: [baseColor, baseColor, highlightColor, baseColor, baseColor],
          stops: const [0, 0.35, 0.5, 0.65, 1],
        ),
        borderRadius: AppDesign.rounded(radius),
      ),
    );
  }
}

class _SkeletonBorderPainter extends CustomPainter {
  final double progress;
  final double radius;
  final Color shineColor;

  const _SkeletonBorderPainter({
    required this.progress,
    required this.radius,
    required this.shineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    final border = RRect.fromRectAndRadius(rect, AppDesign.radius(radius));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = LinearGradient(
        begin: Alignment(-2.5 + progress * 3, -0.25),
        end: Alignment(-0.5 + progress * 3, -0.25),
        colors: [
          Colors.transparent,
          Colors.transparent,
          shineColor,
          Colors.transparent,
          Colors.transparent,
        ],
        stops: const [0, 0.35, 0.5, 0.65, 1],
      ).createShader(rect);

    canvas.drawRRect(border, paint);
  }

  @override
  bool shouldRepaint(covariant _SkeletonBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        oldDelegate.shineColor != shineColor;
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
