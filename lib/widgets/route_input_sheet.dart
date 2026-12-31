/// Route input panel — styled like Google Maps route entry.
///
/// Provides:
/// - Origin / destination search fields (Photon autocomplete)
/// - "My location" shortcut for origin
/// - Swap button
/// - Adjustable radius slider
/// - Calculate / Cancel actions
library;

import 'dart:async';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/route_provider.dart';
import '../services/place_suggestions_service.dart';
import '../config/design_tokens.dart';

// ─── Public entry point ───────────────────────────────────────────────────────

/// Overlays the route input panel on the map stack.
class RouteInputOverlay extends StatelessWidget {
  const RouteInputOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, _) {
        final isVisible = routeProvider.isInputting || routeProvider.isLoading;
        return _RouteInputPanel(
          routeProvider: routeProvider,
          isVisible: isVisible,
        );
      },
    );
  }
}

// ─── Panel ────────────────────────────────────────────────────────────────────

class _RouteInputPanel extends StatefulWidget {
  final RouteProvider routeProvider;
  final bool isVisible;
  const _RouteInputPanel({
    required this.routeProvider,
    required this.isVisible,
  });

  @override
  State<_RouteInputPanel> createState() => _RouteInputPanelState();
}

class _RouteInputPanelState extends State<_RouteInputPanel> {
  final _originController = TextEditingController();
  final _destController = TextEditingController();
  final _originFocus = FocusNode();
  final _destFocus = FocusNode();

  final PlaceSuggestionsService _suggestions = PlaceSuggestionsService();

  List<PlaceSuggestion> _originSuggestions = [];
  List<PlaceSuggestion> _destSuggestions = [];
  Timer? _debounce;
  bool _originLoading = false;
  bool _destLoading = false;
  bool _showOriginSuggestions = false;
  bool _showDestSuggestions = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill from existing provider state
    final rp = widget.routeProvider;
    if (rp.origin != null) _originController.text = rp.origin!.displayName;
    if (rp.destination != null) {
      _destController.text = rp.destination!.displayName;
    }
  }

  @override
  void dispose() {
    _originController.dispose();
    _destController.dispose();
    _originFocus.dispose();
    _destFocus.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String query, bool isOrigin) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        if (isOrigin) {
          _originSuggestions = [];
          _showOriginSuggestions = false;
        } else {
          _destSuggestions = [];
          _showDestSuggestions = false;
        }
      });
      return;
    }

    setState(() {
      if (isOrigin) {
        _originLoading = true;
      } else {
        _destLoading = true;
      }
    });

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final results = await _suggestions.getSuggestions(query);
      if (!mounted) return;
      setState(() {
        if (isOrigin) {
          _originSuggestions = results;
          _originLoading = false;
          _showOriginSuggestions = true;
        } else {
          _destSuggestions = results;
          _destLoading = false;
          _showDestSuggestions = true;
        }
      });
    });
  }

  void _selectOrigin(PlaceSuggestion s) {
    _originController.text = s.displayName;
    widget.routeProvider.setOrigin(s);
    setState(() {
      _showOriginSuggestions = false;
      _originSuggestions = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _selectDest(PlaceSuggestion s) {
    _destController.text = s.displayName;
    widget.routeProvider.setDestination(s);
    setState(() {
      _showDestSuggestions = false;
      _destSuggestions = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _useMyLocation() {
    final pos = context.read<GasStationsProvider>().userPosition;
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ubicación no disponible. Activa el GPS.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    widget.routeProvider.setOriginFromPosition(pos);
    _originController.text = 'Mi ubicación';
    setState(() {
      _showOriginSuggestions = false;
    });
    FocusScope.of(context).unfocus();
  }

  void _swap() {
    widget.routeProvider.swapOriginDestination();
    final tmp = _originController.text;
    _originController.text = _destController.text;
    _destController.text = tmp;
    setState(() {
      _showOriginSuggestions = false;
      _showDestSuggestions = false;
    });
  }

  bool get _canCalculate =>
      widget.routeProvider.origin != null &&
      widget.routeProvider.destination != null;

  void _calculate() {
    FocusScope.of(context).unfocus();
    final gsProvider = context.read<GasStationsProvider>();
    widget.routeProvider.calculateRoute(
      allStations: gsProvider.allFilteredStations,
      fuelType: gsProvider.selectedFuelType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
    final top = isLandscape
        ? MediaQuery.paddingOf(context).top + 8
        : MediaQuery.paddingOf(context).top + 80;
    final rp = widget.routeProvider;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      top: widget.isVisible ? top : -800,
      left: 12,
      right: 12,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 400),
        opacity: widget.isVisible ? 1.0 : 0.0,
        child: ExcludeFocus(
          excluding: !widget.isVisible,
          child: ClipRRect(
            borderRadius: AppDesign.rounded(AppDesign.cardRadius),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow.withAlpha(
                    isDark ? 220 : 230,
                  ),
                  borderRadius: AppDesign.rounded(AppDesign.cardRadius),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withAlpha(80),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withAlpha(
                        isDark ? 60 : 25,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Header ──────────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.route_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Planificar ruta',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              rp.cancelInput();
                            },
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // ── Origin / Destination fields ──────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Connector dots + swap
                          Column(
                            children: [
                              _Dot(
                                color: theme.colorScheme.primary,
                                icon: Icons.trip_origin,
                              ),
                              Container(
                                width: 2,
                                height: 20,
                                color: theme.colorScheme.outlineVariant,
                              ),
                              GestureDetector(
                                onTap: _swap,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.swap_vert_rounded,
                                    size: 14,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                              Container(
                                width: 2,
                                height: 20,
                                color: theme.colorScheme.outlineVariant,
                              ),
                              _Dot(
                                color: theme.colorScheme.error,
                                icon: Icons.place_rounded,
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          // Text fields
                          Expanded(
                            child: Column(
                              children: [
                                // Origin
                                _SearchField(
                                  controller: _originController,
                                  focusNode: _originFocus,
                                  hint: 'Origen',
                                  isLoading: _originLoading,
                                  onChanged: (v) => _search(v, true),
                                  suffix: IconButton(
                                    icon: Icon(
                                      Icons.my_location_rounded,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                    onPressed: _useMyLocation,
                                    tooltip: 'Mi ubicación',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Destination
                                _SearchField(
                                  controller: _destController,
                                  focusNode: _destFocus,
                                  hint: 'Destino',
                                  isLoading: _destLoading,
                                  onChanged: (v) => _search(v, false),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Origin suggestions ──────────────────────────────────────
                    if (_showOriginSuggestions && _originSuggestions.isNotEmpty)
                      _SuggestionList(
                        suggestions: _originSuggestions,
                        onSelect: _selectOrigin,
                      ),

                    // ── Dest suggestions ────────────────────────────────────────
                    if (_showDestSuggestions && _destSuggestions.isNotEmpty)
                      _SuggestionList(
                        suggestions: _destSuggestions,
                        onSelect: _selectDest,
                      ),

                    const SizedBox(height: 12),

                    // ── Radius slider ────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDesign.controlRadius,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Radio de búsqueda',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: AppDesign.rounded(
                                    AppDesign.chipRadius,
                                  ),
                                ),
                                child: Text(
                                  '${rp.radiusKm.toStringAsFixed(0)} km',
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 14,
                              ),
                            ),
                            child: Slider(
                              value: rp.radiusKm,
                              min: 1,
                              max: 20,
                              divisions: 19,
                              onChanged: (v) => rp.setRadiusKm(v),
                              activeColor: theme.colorScheme.primary,
                              inactiveColor: theme.colorScheme.primary
                                  .withAlpha(40),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),

                    // ── Actions ──────────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                      child: rp.isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Calculando ruta…',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          : SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: _canCalculate ? _calculate : null,
                                icon: const Icon(
                                  Icons.directions_rounded,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Calcular ruta',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppDesign.rounded(
                                      AppDesign.controlRadius,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),

                    // Error message
                    if (rp.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          rp.errorMessage!,
                          style: TextStyle(
                            color: theme.colorScheme.error,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _Dot extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _Dot({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, color: color, size: 16);
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final Widget? suffix;

  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.isLoading,
    required this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(160),
        borderRadius: AppDesign.rounded(AppDesign.controlRadius),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(60),
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        style: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: theme.colorScheme.onSurfaceVariant.withAlpha(160),
            fontSize: 14,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: InputBorder.none,
          suffixIcon: isLoading
              ? Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                )
              : ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, child) {
                    final hasText = value.text.isNotEmpty;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (hasText)
                          IconButton(
                            icon: Icon(
                              Icons.clear_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () {
                              controller.clear();
                              onChanged('');
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        if (hasText && suffix != null) const SizedBox(width: 4),
                        ?suffix,
                        const SizedBox(width: 8),
                      ],
                    );
                  },
                ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 36,
          ),
        ),
      ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion> onSelect;

  const _SuggestionList({required this.suggestions, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 180),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          indent: 48,
          color: theme.colorScheme.outlineVariant.withAlpha(60),
        ),
        itemBuilder: (context, i) {
          final s = suggestions[i];
          return InkWell(
            onTap: () => onSelect(s),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDesign.controlRadius,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.displayName,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          s.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
