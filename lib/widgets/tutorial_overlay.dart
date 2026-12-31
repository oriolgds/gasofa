/// Interactive tutorial overlay with spotlight cutout and tooltip
library;

import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import '../config/design_tokens.dart';

/// Shape of the spotlight cutout around the target widget.
enum SpotlightShape { circle, roundedRect }

/// Where the tooltip card should appear relative to the target.
enum TooltipAlign { above, below }

/// Configuration for a single tutorial step overlay.
class TutorialStepConfig {
  final GlobalKey targetKey;
  final String titleKey;
  final String descriptionKey;
  final SpotlightShape shape;
  final double padding;
  final TooltipAlign tooltipAlign;
  final bool requireTapOnTarget;

  const TutorialStepConfig({
    required this.targetKey,
    required this.titleKey,
    required this.descriptionKey,
    this.shape = SpotlightShape.roundedRect,
    this.padding = 8,
    this.tooltipAlign = TooltipAlign.below,
    this.requireTapOnTarget = true,
  });
}

/// The visual overlay widget that paints the dark background with a cutout
/// and displays the tooltip card.
class TutorialOverlayWidget extends StatefulWidget {
  final TutorialStepConfig config;
  final int stepIndex;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback? onTargetTapped;

  const TutorialOverlayWidget({
    super.key,
    required this.config,
    required this.stepIndex,
    required this.totalSteps,
    required this.onNext,
    required this.onSkip,
    this.onTargetTapped,
  });

  @override
  State<TutorialOverlayWidget> createState() => _TutorialOverlayWidgetState();
}

class _TutorialOverlayWidgetState extends State<TutorialOverlayWidget>
    with TickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  Rect? _targetRect;
  late Ticker _positionTicker;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );

    _positionTicker = createTicker((_) {
      _updateTargetPosition();
    });
    _positionTicker.start();

    _findTarget();
    _animController.forward();
  }

  @override
  void didUpdateWidget(TutorialOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Always re-find the target on any update — this handles the case where
    // Visibility(maintainState:true) mounts the widget before the target is
    // scrolled into its final position. Without this, the tooltip would use a
    // stale/null rect from initState.
    _findTarget();
    if (oldWidget.stepIndex != widget.stepIndex) {
      _animController.reset();
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _positionTicker.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _updateTargetPosition() {
    if (!mounted) return;
    final ctx = widget.config.targetKey.currentContext;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box != null && box.attached && box.hasSize && box.size != Size.zero) {
        final position = box.localToGlobal(Offset.zero);
        final newRect = Rect.fromLTWH(
          position.dx,
          position.dy,
          box.size.width,
          box.size.height,
        );
        if (_targetRect != newRect) {
          setState(() {
            _targetRect = newRect;
          });
        }
      }
    }
  }

  void _findTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = widget.config.targetKey.currentContext;
      if (ctx != null) {
        final box = ctx.findRenderObject() as RenderBox?;
        if (box != null &&
            box.attached &&
            box.hasSize &&
            box.size != Size.zero) {
          _updateTargetPosition();
          return;
        }
      }
      // Target not found yet — retry next frame with a short delay
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _findTarget();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenSize = MediaQuery.of(context).size;
    final topPadding = MediaQuery.of(context).padding.top;

    // Use a safe fallback rect (bottom-center) if the target hasn't been found yet
    final effectiveRect =
        _targetRect ??
        Rect.fromCenter(
          center: Offset(screenSize.width / 2, screenSize.height * 0.75),
          width: 200,
          height: 60,
        );

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Stack(
        children: [
          // Dark overlay with cutout
          GestureDetector(
            onTap: () {
              // If requireTapOnTarget, only allow tapping the target area
              if (!widget.config.requireTapOnTarget) {
                widget.onNext();
              }
            },
            child: CustomPaint(
              size: screenSize,
              painter: _SpotlightPainter(
                targetRect: effectiveRect,
                shape: widget.config.shape,
                padding: widget.config.padding,
                overlayOpacity: 0.75,
                overlayColor: colorScheme.scrim,
                borderColor: colorScheme.outline,
              ),
            ),
          ),

          // Target tap area (invisible GestureDetector positioned exactly over the target)
          Positioned(
            left: effectiveRect.left - widget.config.padding,
            top: effectiveRect.top - widget.config.padding,
            width: effectiveRect.width + widget.config.padding * 2,
            height: effectiveRect.height + widget.config.padding * 2,
            child: GestureDetector(
              onTap: () {
                if (widget.config.requireTapOnTarget) {
                  widget.onTargetTapped?.call();
                }
              },
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
          ),

          // Skip button (top right)
          Positioned(
            top: topPadding + 12,
            right: 20,
            child: GestureDetector(
              onTap: widget.onSkip,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDesign.controlRadius,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.inverseSurface.withAlpha(220),
                  borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                  border: Border.all(
                    color: colorScheme.onInverseSurface.withAlpha(60),
                    width: 1,
                  ),
                ),
                child: Text(
                  'tutorial_skip'.tr(),
                  style: TextStyle(
                    color: colorScheme.onInverseSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),

          // Tooltip card
          _buildTooltip(context, screenSize),
        ],
      ),
    );
  }

  Widget _buildTooltip(BuildContext context, Size screenSize) {
    final colorScheme = Theme.of(context).colorScheme;
    final config = widget.config;
    final tooltipMargin = AppDesign.screenPadding;
    final tooltipMaxWidth = min(340.0, screenSize.width - tooltipMargin * 2);

    // Use the effective rect (with fallback) for positioning
    final rect =
        _targetRect ??
        Rect.fromCenter(
          center: Offset(screenSize.width / 2, screenSize.height * 0.75),
          width: 200,
          height: 60,
        );

    // Calculate tooltip position
    double tooltipTop;
    if (config.tooltipAlign == TooltipAlign.above) {
      tooltipTop = rect.top - config.padding - 16;
    } else {
      tooltipTop = rect.bottom + config.padding + 16;
    }

    // Ensure tooltip stays on screen vertically
    if (tooltipTop < MediaQuery.of(context).padding.top + 60) {
      tooltipTop = MediaQuery.of(context).padding.top + 60;
    }
    if (tooltipTop > screenSize.height - 200) {
      tooltipTop = rect.top - config.padding - 180;
    }

    // Horizontal centering: try to center on the target
    double tooltipLeft = rect.center.dx - tooltipMaxWidth / 2;
    tooltipLeft = tooltipLeft.clamp(
      tooltipMargin,
      screenSize.width - tooltipMaxWidth - tooltipMargin,
    );

    return Positioned(
      top: tooltipTop,
      left: tooltipLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: tooltipMaxWidth),
        padding: AppDesign.cardPadding,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withAlpha(60),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              config.titleKey.tr(),
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.none,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              config.descriptionKey.tr(),
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w400,
                decoration: TextDecoration.none,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),

            // Bottom row: pagination dots + next/got-it button
            Row(
              children: [
                // Dots
                ...List.generate(widget.totalSteps, (i) {
                  final isActive = i == widget.stepIndex;
                  return Container(
                    width: isActive ? 20 : 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant.withAlpha(60),
                      borderRadius: AppDesign.rounded(4),
                    ),
                  );
                }),
                const Spacer(),

                // Action button
                if (!config.requireTapOnTarget)
                  GestureDetector(
                    onTap: widget.onNext,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.stepIndex == widget.totalSteps - 1
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        color: colorScheme.onPrimary,
                        size: 20,
                      ),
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

/// CustomPainter that draws a dark semi-transparent overlay with a shaped cutout.
class _SpotlightPainter extends CustomPainter {
  final Rect targetRect;
  final SpotlightShape shape;
  final double padding;
  final double overlayOpacity;
  final Color overlayColor;
  final Color borderColor;

  _SpotlightPainter({
    required this.targetRect,
    required this.shape,
    required this.padding,
    required this.overlayOpacity,
    required this.overlayColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = overlayColor.withAlpha((overlayOpacity * 255).round());

    // Full screen path
    final fullPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Cutout path
    final cutoutPath = Path();
    if (shape == SpotlightShape.circle) {
      final center = targetRect.center;
      final radius = (targetRect.longestSide / 2) + padding;
      cutoutPath.addOval(Rect.fromCircle(center: center, radius: radius));
    } else {
      cutoutPath.addRRect(
        RRect.fromRectAndRadius(
          targetRect.inflate(padding),
          AppDesign.radius(AppDesign.controlRadius),
        ),
      );
    }

    // Combine: full screen minus cutout
    final combinedPath = Path.combine(
      PathOperation.difference,
      fullPath,
      cutoutPath,
    );

    canvas.drawPath(combinedPath, overlayPaint);

    // Optional: Draw a subtle glow/border around the cutout
    final borderPaint = Paint()
      ..color = borderColor.withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    if (shape == SpotlightShape.circle) {
      final center = targetRect.center;
      final radius = (targetRect.longestSide / 2) + padding;
      canvas.drawCircle(center, radius, borderPaint);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          targetRect.inflate(padding),
          AppDesign.radius(AppDesign.controlRadius),
        ),
        borderPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.targetRect != targetRect ||
      old.shape != shape ||
      old.padding != padding ||
      old.overlayColor != overlayColor ||
      old.borderColor != borderColor;
}
