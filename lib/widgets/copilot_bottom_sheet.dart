/// Bottom sheet that shows the AI Copilot analysis for a simulated detour.
///
/// Flow:
/// 1. Opens with a shimmer "typing" animation.
/// 2. Runs the detour calculation + AI call in the background.
/// 3. Swaps shimmer → final text via [AnimatedSwitcher].
library;

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../services/ai_copilot_service.dart';

/// Shows the copilot bottom sheet as a modal.
///
/// [routeStation]  — the station "on route" (higher price).
/// [detourStation] — the cheaper station that requires a detour.
/// [fuelType]      — the currently selected fuel type.
/// [extraDistanceKm] — simulated extra distance for the detour.
void showCopilotSheet(
  BuildContext context, {
  required GasStation routeStation,
  required GasStation detourStation,
  required FuelType fuelType,
  double extraDistanceKm = 5.0,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withAlpha(90),
    builder: (_) => _CopilotBottomSheet(
      routeStation: routeStation,
      detourStation: detourStation,
      fuelType: fuelType,
      extraDistanceKm: extraDistanceKm,
    ),
  );
}

// ─── Bottom Sheet ────────────────────────────────────────────────────────────

class _CopilotBottomSheet extends StatefulWidget {
  final GasStation routeStation;
  final GasStation detourStation;
  final FuelType fuelType;
  final double extraDistanceKm;

  const _CopilotBottomSheet({
    required this.routeStation,
    required this.detourStation,
    required this.fuelType,
    required this.extraDistanceKm,
  });

  @override
  State<_CopilotBottomSheet> createState() => _CopilotBottomSheetState();
}

class _CopilotBottomSheetState extends State<_CopilotBottomSheet> {
  final AiCopilotService _copilot = AiCopilotService();
  String? _message;
  DetourAnalysis? _analysis;

  @override
  void initState() {
    super.initState();
    _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    final routePrice =
        widget.routeStation.getPrice(widget.fuelType) ?? 0.0;
    final detourPrice =
        widget.detourStation.getPrice(widget.fuelType) ?? 0.0;

    // 1. Deterministic calculation
    final analysis = _copilot.calculateDetour(
      routePrice: routePrice,
      detourPrice: detourPrice,
      extraDistanceKm: widget.extraDistanceKm,
    );

    // 2. AI message (with automatic fallback)
    final message = await _copilot.getCopilotMessage(
      analysis: analysis,
      detourStationName: widget.detourStation.name,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: widget.extraDistanceKm,
    );

    if (mounted) {
      setState(() {
        _analysis = analysis;
        _message = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                          'Análisis de desvío',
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
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _message == null
                    ? _CopilotShimmer(key: const ValueKey('shimmer'))
                    : _CopilotResult(
                        key: const ValueKey('result'),
                        message: _message!,
                        analysis: _analysis!,
                        detourStation: widget.detourStation,
                        routeStation: widget.routeStation,
                        fuelType: widget.fuelType,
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
            const SizedBox(height: 20),
            // Summary cards placeholder
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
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

// ─── Result view ─────────────────────────────────────────────────────────────

class _CopilotResult extends StatelessWidget {
  final String message;
  final DetourAnalysis analysis;
  final GasStation detourStation;
  final GasStation routeStation;
  final FuelType fuelType;

  const _CopilotResult({
    super.key,
    required this.message,
    required this.analysis,
    required this.detourStation,
    required this.routeStation,
    required this.fuelType,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profitable = analysis.isProfitable;

    final accentColor = profitable
        ? const Color(0xFF2E7D32) // green
        : const Color(0xFFE57373); // red

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI message bubble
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                profitable
                    ? Icons.thumb_up_alt_rounded
                    : Icons.info_outline_rounded,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14.5,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Numeric summary cards
        Row(
          children: [
            _SummaryChip(
              label: 'Ahorro bruto',
              value: '${analysis.grossSavings.toStringAsFixed(2)}€',
              icon: Icons.savings_rounded,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 10),
            _SummaryChip(
              label: 'Coste desvío',
              value: '${analysis.detourCost.toStringAsFixed(2)}€',
              icon: Icons.route_rounded,
              color: const Color(0xFFE57373),
            ),
            const SizedBox(width: 10),
            _SummaryChip(
              label: 'Neto',
              value: '${analysis.netSavings.toStringAsFixed(2)}€',
              icon: profitable
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: accentColor,
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Station comparison
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: _StationPriceColumn(
                  label: 'En ruta',
                  stationName: routeStation.name,
                  price: routeStation.getPrice(fuelType),
                  theme: theme,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: theme.colorScheme.outlineVariant.withAlpha(100),
              ),
              Expanded(
                child: _StationPriceColumn(
                  label: 'Desvío',
                  stationName: detourStation.name,
                  price: detourStation.getPrice(fuelType),
                  theme: theme,
                  isHighlighted: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Small helper widgets ────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(30)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StationPriceColumn extends StatelessWidget {
  final String label;
  final String stationName;
  final double? price;
  final ThemeData theme;
  final bool isHighlighted;

  const _StationPriceColumn({
    required this.label,
    required this.stationName,
    required this.price,
    required this.theme,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stationName,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            price != null ? '${price!.toStringAsFixed(3)} €/L' : '-',
            style: TextStyle(
              color: isHighlighted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Compact banner for the map (route mode) ---------------------------------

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
      onTap: () => showCopilotSheet(
        context,
        routeStation: routeStation,
        detourStation: detourStation,
        fuelType: fuelType,
        extraDistanceKm: extraDistanceKm,
      ),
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
                        ? '+${analysis.netSavings.toStringAsFixed(2)}�'
                        : '${analysis.netSavings.toStringAsFixed(2)}�',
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