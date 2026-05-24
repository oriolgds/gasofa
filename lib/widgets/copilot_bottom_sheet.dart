/// Bottom sheet that shows the AI Copilot analysis for a simulated detour.
///
/// Flow:
/// 1. Opens with a shimmer "typing" animation if generating.
/// 2. Reads the detailed message from RouteProvider.
/// 3. Displays the full Markdown analysis via [AnimatedSwitcher].
library;

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:provider/provider.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../services/ai_copilot_service.dart';
import '../providers/route_provider.dart';

/// Shows the copilot bottom sheet as a modal.
void showCopilotSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withAlpha(90),
    builder: (_) => const _CopilotBottomSheet(),
  );
}

// ─── Bottom Sheet ────────────────────────────────────────────────────────────

class _CopilotBottomSheet extends StatelessWidget {
  const _CopilotBottomSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rp = context.watch<RouteProvider>();
    final detailedMessage = rp.copilotDetailedMessage;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 60 : 30),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withAlpha(40),
                          theme.colorScheme.tertiary.withAlpha(30),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Copiloto Inteligente',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Análisis de desvío detallado',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Content — shimmer or result
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: detailedMessage == null
                        ? const _CopilotShimmer(key: ValueKey('shimmer'))
                        : _CopilotResult(
                            key: const ValueKey('result'),
                            message: detailedMessage,
                            analysis: rp.copilotAnalysis,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shimmer (AI "typing" effect) ────────────────────────────────────────────

class _CopilotShimmer extends StatelessWidget {
  const _CopilotShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8);
    final highlightColor =
        isDark ? const Color(0xFF3D3D3D) : const Color(0xFFF5F5F5);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: const Duration(milliseconds: 1400),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Simulates AI text — line 1 (full width)
            Container(
              height: 14,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 10),
            // Line 2 (3/4 width)
            Container(
              height: 14,
              width: MediaQuery.sizeOf(context).width * 0.65,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 10),
            // Line 3 (half width)
            Container(
              height: 14,
              width: MediaQuery.sizeOf(context).width * 0.45,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Result view ─────────────────────────────────────────────────────────────

class _CopilotResult extends StatelessWidget {
  final String message;
  final DetourAnalysis? analysis;

  const _CopilotResult({
    super.key,
    required this.message,
    this.analysis,
  });

  @override
  Widget build(BuildContext context) {
    final profitable = analysis?.isProfitable ?? true;

    final accentColor = profitable
        ? const Color(0xFF2E7D32) // green
        : const Color(0xFFE57373); // red

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI message bubble with Markdown
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: accentColor.withAlpha(18),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withAlpha(40),
              width: 1,
            ),
          ),
          child: MarkdownBody(
            data: message,
            styleSheet: MarkdownStyleSheet(
              p: const TextStyle(
                fontSize: 14,
                height: 1.4,
              ),
              strong: TextStyle(
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
              listBullet: TextStyle(
                color: accentColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact inline banner shown at the bottom of the map when a route is active
/// and the copilot has a suggestion ready. Tapping it opens the full sheet.
class CopilotBanner extends StatelessWidget {
  final String message;
  final DetourAnalysis analysis;
  final GasStation detourStation;
  final GasStation routeStation;
  final FuelType fuelType;
  final double extraDistanceKm;

  const CopilotBanner({
    super.key,
    required this.message,
    required this.analysis,
    required this.detourStation,
    required this.routeStation,
    required this.fuelType,
    required this.extraDistanceKm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profitable = analysis.isProfitable;
    final accentColor =
        profitable ? const Color(0xFF2E7D32) : const Color(0xFFE57373);

    return GestureDetector(
      onTap: () => showCopilotSheet(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accentColor.withAlpha(60), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(
                theme.brightness == Brightness.dark ? 50 : 20,
              ),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary.withAlpha(50),
                    theme.colorScheme.tertiary.withAlpha(40),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: theme.colorScheme.primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Copiloto IA',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: accentColor.withAlpha(40)),
                  ),
                  child: Text(
                    profitable
                        ? '+${analysis.netSavings.toStringAsFixed(2)}€'
                        : '${analysis.netSavings.toStringAsFixed(2)}€',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant.withAlpha(120),
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
