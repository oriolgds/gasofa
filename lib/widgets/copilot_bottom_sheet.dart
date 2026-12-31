/// Bottom sheet that shows the AI Copilot analysis for a simulated detour.
///
/// Flow:
/// 1. Opens with a shimmer "typing" animation if generating.
/// 2. Reads the detailed message from RouteProvider.
/// 3. Displays the full Markdown analysis via [AnimatedSwitcher].
library;

import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/refuel_strategy.dart';
import '../services/ai_copilot_service.dart';
import '../services/preferences_service.dart';
import '../providers/route_provider.dart';
import '../providers/gas_stations_provider.dart';
import '../screens/station_detail_screen.dart';
import 'bouncing_widget.dart';
import 'blinking_cursor.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';

/// Shows the stop-planning bottom sheet as a modal.
///
/// The sheet works independently of the copilot feature flag: the refuel
/// strategy is computed locally, and only the AI intro message depends on
/// [AiCopilotService.isCopilotEnabled].
void showCopilotSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    // The app theme enables the built-in drag handle globally; this sheet
    // draws its own handle, so disable the built-in one to avoid duplicates.
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: Theme.of(context).colorScheme.scrim.withAlpha(90),
    builder: (_) => const _CopilotBottomSheet(),
  );
}

// ─── Bottom Sheet ────────────────────────────────────────────────────────────

class _CopilotBottomSheet extends StatefulWidget {
  const _CopilotBottomSheet();

  @override
  State<_CopilotBottomSheet> createState() => _CopilotBottomSheetState();
}

class _CopilotBottomSheetState extends State<_CopilotBottomSheet> {
  bool _formSubmitted = false;
  double _tankCapacity = 50.0;
  double _consumption = 6.5;
  double _fuelFraction = 0.5;
  bool _isRoundTrip = false;
  late final TextEditingController _tankCapacityController;
  late final TextEditingController _consumptionController;

  @override
  void initState() {
    super.initState();
    _tankCapacityController = TextEditingController(
      text: _tankCapacity.toString(),
    );
    _consumptionController = TextEditingController(
      text: _consumption.toString(),
    );
    _loadPrefs();
  }

  @override
  void dispose() {
    _tankCapacityController.dispose();
    _consumptionController.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await PreferencesService.getInstance();
    if (mounted) {
      setState(() {
        _tankCapacity = prefs.tankCapacity;
        _consumption = prefs.fuelConsumption;
        _fuelFraction = prefs.fuelFraction;
        _isRoundTrip = prefs.isRoundTrip;
        _tankCapacityController.text = _tankCapacity.toString();
        _consumptionController.text = _consumption.toString();
      });
    }
  }

  void _submit() async {
    final prefs = await PreferencesService.getInstance();
    await prefs.setTankCapacity(_tankCapacity);
    await prefs.setFuelConsumption(_consumption);
    await prefs.setFuelFraction(_fuelFraction);
    await prefs.setIsRoundTrip(_isRoundTrip);

    setState(() => _formSubmitted = true);

    if (!mounted) return;

    final rp = context.read<RouteProvider>();
    final gs = context.read<GasStationsProvider>();
    rp.generateMultiStopStrategy(
      tankCapacityLiters: _tankCapacity,
      consumptionPer100km: _consumption,
      currentFuelFraction: _fuelFraction,
      fuelType: gs.selectedFuelType,
      isRoundTrip: _isRoundTrip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rp = context.watch<RouteProvider>();

    // We show detailed message from either strategy (multistop or simple detour)
    // but only if form is submitted.

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(
          top: AppDesign.radius(AppDesign.cardRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withAlpha(isDark ? 60 : 30),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppDesign.sectionSpacing,
            AppDesign.controlRadius,
            AppDesign.sectionSpacing,
            AppDesign.sectionSpacing,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: AppDesign.rounded(2),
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
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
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
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Content — form, shimmer or result
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: !_formSubmitted
                        ? _buildForm(context, theme)
                        : (rp.refuelStrategy == null
                              ? const _CopilotShimmer(key: ValueKey('shimmer'))
                              : _CopilotResult(
                                  key: const ValueKey('result'),
                                  strategy: rp.refuelStrategy!,
                                  introMessage: rp.copilotDetailedMessage,
                                  isGenerating: rp.isCopilotDetailedGenerating,
                                )),
                  ),
                ),
              ),
              if (_formSubmitted) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(() => _formSubmitted = false),
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Modificar datos del vehículo'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, ThemeData theme) {
    return Column(
      key: const ValueKey('form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Para calcular tu estrategia ideal de paradas, necesitamos conocer tu vehículo:',
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _tankCapacityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Depósito (L)',
                  border: OutlineInputBorder(
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  ),
                  prefixIcon: const Icon(Icons.local_gas_station),
                ),
                onChanged: (v) => _tankCapacity = double.tryParse(v) ?? 50.0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _consumptionController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Consumo (L/100 km)',
                  border: OutlineInputBorder(
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  ),
                  prefixIcon: const Icon(Icons.speed),
                ),
                onChanged: (v) => _consumption = double.tryParse(v) ?? 6.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Tipo de trayecto:',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Solo ida')),
                selected: !_isRoundTrip,
                showCheckmark: false,
                onSelected: (selected) {
                  if (selected) setState(() => _isRoundTrip = false);
                },
                avatar: Icon(
                  Icons.trending_flat,
                  size: 16,
                  color: !_isRoundTrip
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                selectedColor: theme.colorScheme.primaryContainer,
                checkmarkColor: theme.colorScheme.onPrimaryContainer,
                labelStyle: TextStyle(
                  color: !_isRoundTrip
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: !_isRoundTrip
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Ida y vuelta')),
                selected: _isRoundTrip,
                showCheckmark: false,
                onSelected: (selected) {
                  if (selected) setState(() => _isRoundTrip = true);
                },
                avatar: Icon(
                  Icons.sync,
                  size: 16,
                  color: _isRoundTrip
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                selectedColor: theme.colorScheme.primaryContainer,
                checkmarkColor: theme.colorScheme.onPrimaryContainer,
                labelStyle: TextStyle(
                  color: _isRoundTrip
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: _isRoundTrip
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Nivel actual de combustible:',
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _FuelGauge(
          value: _fuelFraction,
          onChanged: (v) => setState(() => _fuelFraction = v),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            ),
          ),
          child: const Text(
            'Calcular Estrategia',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

/// Semicircular fuel gauge, like the one in a car dashboard. The user taps or
/// drags on the dial to move the needle from empty (E) to full (F); the value
/// is reported in 1% steps.
class _FuelGauge extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _FuelGauge({required this.value, required this.onChanged});

  static const double _height = 176;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final center = Offset(width / 2, _height - 62);
        final radius = math.min(width / 2 - 36, _height - 92);

        void updateFromPosition(Offset position) {
          final dx = position.dx - center.dx;
          final dy = position.dy - center.dy;
          var angle = math.atan2(dy, dx);
          if (angle < 0) angle += 2 * math.pi;
          // The dial spans pi (E, left) to 2 pi (F, right) over the top.
          if (angle < math.pi) {
            // Touch below the pivot: snap to the nearer end.
            angle = angle < math.pi / 2 ? 2 * math.pi : math.pi;
          }
          final fraction = ((angle - math.pi) / math.pi).clamp(0.0, 1.0);
          final rounded = (fraction * 100).round() / 100;
          if (rounded != value) {
            onChanged(rounded);
            HapticFeedback.selectionClick();
          }
        }

        return SizedBox(
          height: _height,
          width: width,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => updateFromPosition(d.localPosition),
            onPanStart: (d) => updateFromPosition(d.localPosition),
            onPanUpdate: (d) => updateFromPosition(d.localPosition),
            child: CustomPaint(
              painter: _FuelGaugePainter(
                center: center,
                radius: radius,
                value: value,
                primaryColor: theme.colorScheme.primary,
                trackColor: theme.colorScheme.surfaceContainerHighest,
                labelColor: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FuelGaugePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final double value;
  final Color primaryColor;
  final Color trackColor;
  final Color labelColor;

  const _FuelGaugePainter({
    required this.center,
    required this.radius,
    required this.value,
    required this.primaryColor,
    required this.trackColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    if (value > 0) {
      final progressPaint = Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, math.pi, math.pi * value, false, progressPaint);
    }

    // Needle from the pivot to the current fraction.
    final angle = math.pi + math.pi * value;
    final tip = Offset(
      center.dx + radius * 0.82 * math.cos(angle),
      center.dy + radius * 0.82 * math.sin(angle),
    );
    final needlePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needlePaint);
    canvas.drawCircle(
      center,
      7,
      Paint()..color = primaryColor,
    );

    // Bottom row: E, percentage, F.
    final labelOffset = center.dy + 20;
    _drawLabel(canvas, 'E', Offset(center.dx - radius, labelOffset));
    _drawLabel(canvas, 'F', Offset(center.dx + radius, labelOffset));
    _drawLabel(
      canvas,
      '${(value * 100).round()} %',
      Offset(center.dx, labelOffset),
      big: true,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    bool big = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: big ? primaryColor : labelColor,
          fontSize: big ? 22 : 14,
          fontWeight: big ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _FuelGaugePainter old) =>
      old.value != value ||
      old.center != center ||
      old.radius != radius ||
      old.primaryColor != primaryColor ||
      old.trackColor != trackColor ||
      old.labelColor != labelColor;
}

// ─── Shimmer (AI "typing" effect) ────────────────────────────────────────────

class _CopilotShimmer extends StatelessWidget {
  const _CopilotShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.surfaceContainerHigh;
    final highlightColor = theme.brightness == Brightness.dark
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.surfaceContainerLow;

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
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: AppDesign.rounded(6),
              ),
            ),
            const SizedBox(height: 10),
            // Line 2 (3/4 width)
            Container(
              height: 14,
              width: MediaQuery.sizeOf(context).width * 0.65,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: AppDesign.rounded(6),
              ),
            ),
            const SizedBox(height: 10),
            // Line 3 (half width)
            Container(
              height: 14,
              width: MediaQuery.sizeOf(context).width * 0.45,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: AppDesign.rounded(6),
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
  final RefuelStrategy strategy;
  final String? introMessage;
  final bool isGenerating;

  const _CopilotResult({
    super.key,
    required this.strategy,
    this.introMessage,
    this.isGenerating = false,
  });

  Future<void> _exportToGoogleMaps(
    BuildContext context,
    RouteProvider rp,
  ) async {
    final origin = rp.origin;
    final destination = rp.destination;
    if (origin == null || destination == null) return;

    final double oneWayDistance = rp.routeResult?.distanceKm ?? 0.0;

    // Build waypoints
    final List<String> waypointCoords = [];
    final bool isRoundTrip = strategy.stops.any(
      (s) => s.distanceFromOriginKm > oneWayDistance,
    );

    // If it's a round trip:
    // Outbound stops, then destination itself, then return stops, ending at origin.
    if (isRoundTrip) {
      // 1. Outbound stops
      for (final stop in strategy.stops) {
        if (stop.distanceFromOriginKm <= oneWayDistance) {
          waypointCoords.add(
            '${stop.station.latitude},${stop.station.longitude}',
          );
        }
      }
      // 2. The turnaround destination
      waypointCoords.add('${destination.lat},${destination.lng}');
      // 3. Return stops
      for (final stop in strategy.stops) {
        if (stop.distanceFromOriginKm > oneWayDistance) {
          waypointCoords.add(
            '${stop.station.latitude},${stop.station.longitude}',
          );
        }
      }
    } else {
      // One-way: just the stops
      for (final stop in strategy.stops) {
        waypointCoords.add(
          '${stop.station.latitude},${stop.station.longitude}',
        );
      }
    }

    final String originStr = '${origin.lat},${origin.lng}';
    final String destinationStr = isRoundTrip
        ? '${origin.lat},${origin.lng}'
        : '${destination.lat},${destination.lng}';

    final String waypointsStr = waypointCoords.join('|');

    final Uri googleMapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${Uri.encodeComponent(originStr)}'
      '&destination=${Uri.encodeComponent(destinationStr)}'
      '${waypointsStr.isNotEmpty ? '&waypoints=${Uri.encodeComponent(waypointsStr)}' : ''}'
      '&travelmode=driving',
    );

    try {
      if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(googleMapsUri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo abrir Google Maps: $e',
              style: TextStyle(color: Theme.of(context).colorScheme.onError),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final savingsColor = isDark
        ? AppColors.priceGood
        : AppColors.priceExcellent;
    final shimmerHighlightColor = isDark
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.surfaceContainerLow;
    final rp = context.read<RouteProvider>();
    final oneWayDistance = rp.routeResult?.distanceKm ?? 0.0;
    final hasIntroMessage = introMessage != null && introMessage!.isNotEmpty;
    // When there is no AI message and nothing is being generated (e.g. the
    // copilot is disabled in remote config), hide the intro area entirely so
    // the stop cards are shown on their own.
    final showIntro = hasIntroMessage || isGenerating;

    Widget buildIntro() {
      if (!showIntro) {
        return const SizedBox.shrink();
      }
      if (!hasIntroMessage) {
        // Show a small shimmer while waiting for LLM
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Shimmer.fromColors(
            baseColor: theme.colorScheme.surfaceContainerHigh,
            highlightColor: shimmerHighlightColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppDesign.rounded(4),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 14,
                  width: 200,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppDesign.rounded(4),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: introMessage!),
              if (isGenerating)
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: BlinkingCursor(),
                ),
            ],
          ),
          style: TextStyle(
            fontSize: 15,
            height: 1.4,
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    if (!strategy.isProfitable) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer.withAlpha(isDark ? 50 : 30),
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          border: Border.all(
            color: theme.colorScheme.error.withAlpha(40),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.error,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ruta fuera de cobertura',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No hay suficientes gasolineras disponibles en la base de datos para planificar esta ruta hasta el final, o tu vehículo no tiene autonomía suficiente para cubrir la distancia entre estaciones.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            if (introMessage != null && introMessage!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow.withAlpha(150),
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withAlpha(50),
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: introMessage!),
                      if (isGenerating)
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: BlinkingCursor(),
                        ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: theme.colorScheme.onSurface,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            if (strategy.stops.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _exportToGoogleMaps(context, rp),
                icon: Icon(
                  Icons.navigation_rounded,
                  color: theme.colorScheme.primary,
                ),
                label: const Text(
                  'Exportar a Google Maps',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  ),
                  side: BorderSide(
                    color: theme.colorScheme.primary.withAlpha(150),
                    width: 1.5,
                  ),
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Paradas posibles en zona de cobertura:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...strategy.stops.asMap().entries.map((e) {
                final i = e.key;
                final stop = e.value;
                final isReturnLeg =
                    oneWayDistance > 0 &&
                    stop.distanceFromOriginKm > oneWayDistance;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StopCard(
                    stop: stop,
                    index: i + 1,
                    isReturnLeg: isReturnLeg,
                  ),
                );
              }),
            ],
          ],
        ),
      );
    }

    if (strategy.numberOfStops == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withAlpha(isDark ? 50 : 30),
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          border: Border.all(
            color: theme.colorScheme.primary.withAlpha(40),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: theme.colorScheme.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin paradas necesarias',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tienes combustible suficiente para llegar a tu destino sin necesidad de parar a repostar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            if (showIntro) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow.withAlpha(150),
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withAlpha(50),
                  ),
                ),
                child: !hasIntroMessage
                    ? Shimmer.fromColors(
                        baseColor: theme.colorScheme.surfaceContainerHigh,
                        highlightColor: shimmerHighlightColor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 10,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: AppDesign.rounded(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 10,
                              width: 150,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: AppDesign.rounded(4),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Text(
                        introMessage!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: theme.colorScheme.onSurface,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildIntro(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: savingsColor.withAlpha(20),
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            border: Border.all(color: savingsColor.withAlpha(40)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ahorro Total Estimado',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: savingsColor,
                    ),
                  ),
                  Text(
                    '+${strategy.totalSavings.toStringAsFixed(2)} €',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: savingsColor,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Coste del Repostaje',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${strategy.totalCost.toStringAsFixed(2)} €',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _exportToGoogleMaps(context, rp),
          icon: Icon(
            Icons.navigation_rounded,
            color: theme.colorScheme.primary,
          ),
          label: const Text(
            'Exportar a Google Maps',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            ),
            side: BorderSide(
              color: theme.colorScheme.primary.withAlpha(150),
              width: 1.5,
            ),
            foregroundColor: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Estrategia de Paradas',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        ...strategy.stops.asMap().entries.map((e) {
          final i = e.key;
          final stop = e.value;
          final isReturnLeg =
              oneWayDistance > 0 && stop.distanceFromOriginKm > oneWayDistance;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _StopCard(
              stop: stop,
              index: i + 1,
              isReturnLeg: isReturnLeg,
            ),
          );
        }),
      ],
    );
  }
}

class _StopCard extends StatelessWidget {
  final RefuelStop stop;
  final int index;
  final bool isReturnLeg;

  const _StopCard({
    required this.stop,
    required this.index,
    this.isReturnLeg = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BouncingWidget(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StationDetailScreen(station: stop.station),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withAlpha(60),
          ),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withAlpha(isDark ? 40 : 10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$index',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    stop.station.name,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isReturnLeg
                        ? theme.colorScheme.tertiaryContainer
                        : theme.colorScheme.secondaryContainer,
                    borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isReturnLeg
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,
                        size: 13,
                        color: isReturnLeg
                            ? theme.colorScheme.onTertiaryContainer
                            : theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${stop.distanceFromOriginKm.toStringAsFixed(0)} km',
                        style: TextStyle(
                          color: isReturnLeg
                              ? theme.colorScheme.onTertiaryContainer
                              : theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoChip(
                  icon: Icons.water_drop,
                  label: 'Llenar',
                  value: '${stop.litersToFill.toStringAsFixed(1)} L',
                ),
                _InfoChip(
                  icon: Icons.sell,
                  label: 'Precio',
                  value: '${stop.pricePerLiter.toStringAsFixed(3)} €/L',
                ),
                _InfoChip(
                  icon: Icons.payments,
                  label: 'Coste',
                  value: '${stop.cost.toStringAsFixed(2)} €',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

/// Compact inline banner shown at the bottom of the map when a route is active
/// and the copilot has a suggestion ready. Tapping it opens the full sheet.
class CopilotBanner extends StatelessWidget {
  final String? message;
  final DetourAnalysis analysis;
  final GasStation detourStation;
  final GasStation routeStation;
  final FuelType fuelType;
  final double extraDistanceKm;
  final bool isGenerating;

  const CopilotBanner({
    super.key,
    required this.message,
    required this.analysis,
    required this.detourStation,
    required this.routeStation,
    required this.fuelType,
    required this.extraDistanceKm,
    this.isGenerating = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profitable = analysis.isProfitable;
    final accentColor = profitable
        ? AppColors.priceExcellent
        : AppColors.priceHigh;
    final baseColor = theme.colorScheme.surfaceContainerHigh;
    final highlightColor = theme.brightness == Brightness.dark
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.surfaceContainerLow;

    return GestureDetector(
      onTap: () => showCopilotSheet(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          border: Border.all(color: accentColor.withAlpha(60), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withAlpha(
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
                  message == null
                      ? Padding(
                          padding: const EdgeInsets.only(top: 4, right: 16),
                          child: Shimmer.fromColors(
                            baseColor: baseColor,
                            highlightColor: highlightColor,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 12,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    borderRadius: AppDesign.rounded(4),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: 12,
                                  width: 140,
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    borderRadius: AppDesign.rounded(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: message!),
                              if (isGenerating)
                                const WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: BlinkingCursor(),
                                ),
                            ],
                          ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(20),
                    borderRadius: AppDesign.rounded(AppDesign.chipRadius),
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
