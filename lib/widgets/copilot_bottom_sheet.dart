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
import '../services/preferences_service.dart';
import '../providers/route_provider.dart';
import '../providers/gas_stations_provider.dart';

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

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await PreferencesService.getInstance();
    if (mounted) {
      setState(() {
        _tankCapacity = prefs.tankCapacity;
        _consumption = prefs.fuelConsumption;
      });
    }
  }

  void _submit() async {
    final prefs = await PreferencesService.getInstance();
    await prefs.setTankCapacity(_tankCapacity);
    await prefs.setFuelConsumption(_consumption);

    setState(() => _formSubmitted = true);

    if (!mounted) return;
    
    final rp = context.read<RouteProvider>();
    final gs = context.read<GasStationsProvider>();
    rp.generateMultiStopStrategy(
      tankCapacityLiters: _tankCapacity,
      consumptionPer100km: _consumption,
      currentFuelFraction: _fuelFraction,
      fuelType: gs.selectedFuelType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rp = context.watch<RouteProvider>();
    
    // We show detailed message from either strategy (multistop or simple detour) 
    // but only if form is submitted.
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
                        : (detailedMessage == null || rp.refuelStrategy == null
                            ? const _CopilotShimmer(key: ValueKey('shimmer'))
                            : _CopilotResult(
                                key: const ValueKey('result'),
                                message: detailedMessage,
                                analysis: rp.copilotAnalysis,
                              )),
                  ),
                ),
              ),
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
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _tankCapacity.toString(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Capacidad depósito (L)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.local_gas_station),
                ),
                onChanged: (v) => _tankCapacity = double.tryParse(v) ?? 50.0,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: _consumption.toString(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Consumo (L/100km)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.speed),
                ),
                onChanged: (v) => _consumption = double.tryParse(v) ?? 6.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Nivel actual de combustible:',
          style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FuelChip(label: 'Reserva', value: 0.1, selected: _fuelFraction == 0.1, onSelect: (v) => setState(() => _fuelFraction = v)),
            _FuelChip(label: '1/4', value: 0.25, selected: _fuelFraction == 0.25, onSelect: (v) => setState(() => _fuelFraction = v)),
            _FuelChip(label: 'Medio', value: 0.5, selected: _fuelFraction == 0.5, onSelect: (v) => setState(() => _fuelFraction = v)),
            _FuelChip(label: '3/4', value: 0.75, selected: _fuelFraction == 0.75, onSelect: (v) => setState(() => _fuelFraction = v)),
            _FuelChip(label: 'Lleno', value: 1.0, selected: _fuelFraction == 1.0, onSelect: (v) => setState(() => _fuelFraction = v)),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('Calcular Estrategia', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _FuelChip extends StatelessWidget {
  final String label;
  final double value;
  final bool selected;
  final ValueChanged<double> onSelect;

  const _FuelChip({required this.label, required this.value, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelect(value),
      selectedColor: theme.colorScheme.primary.withAlpha(40),
      checkmarkColor: theme.colorScheme.primary,
      labelStyle: TextStyle(
        color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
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
