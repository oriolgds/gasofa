/// Route planning UI: origin/destination search, route radius, and route summary.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../config/design_tokens.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/route_provider.dart';
import '../services/place_suggestions_service.dart';
import '../services/route_service.dart';
import 'app_ui.dart';

class RouteInputOverlay extends StatelessWidget {
  const RouteInputOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RouteProvider>(
      builder: (context, routeProvider, _) {
        return _RouteInputPanel(
          routeProvider: routeProvider,
          isVisible: routeProvider.isInputting || routeProvider.isLoading,
        );
      },
    );
  }
}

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
    final route = widget.routeProvider;
    if (route.origin != null) {
      _originController.text = route.origin!.displayName;
    }
    if (route.destination != null) {
      _destController.text = route.destination!.displayName;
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

  void _selectOrigin(PlaceSuggestion suggestion) {
    _originController.text = suggestion.displayName;
    widget.routeProvider.setOrigin(suggestion);
    setState(() {
      _showOriginSuggestions = false;
      _originSuggestions = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _selectDestination(PlaceSuggestion suggestion) {
    _destController.text = suggestion.displayName;
    widget.routeProvider.setDestination(suggestion);
    setState(() {
      _showDestSuggestions = false;
      _destSuggestions = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _useMyLocation() {
    final position = context.read<GasStationsProvider>().userPosition;
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('route_location_unavailable'.tr())),
      );
      return;
    }
    widget.routeProvider.setOriginFromPosition(position);
    _originController.text = 'your_location'.tr();
    setState(() => _showOriginSuggestions = false);
    FocusScope.of(context).unfocus();
  }

  void _swap() {
    widget.routeProvider.swapOriginDestination();
    final previousOrigin = _originController.text;
    _originController.text = _destController.text;
    _destController.text = previousOrigin;
    setState(() {
      _showOriginSuggestions = false;
      _showDestSuggestions = false;
    });
  }

  bool get _canCalculate =>
      widget.routeProvider.origin != null &&
      widget.routeProvider.destination != null;

  void _calculate() {
    if (!_canCalculate) return;
    FocusScope.of(context).unfocus();
    final stations = context.read<GasStationsProvider>();
    widget.routeProvider.calculateRoute(
      allStations: stations.allFilteredStations,
      fuelType: stations.selectedFuelType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: AppDesign.mediumAnimation,
      curve: Curves.easeOutCubic,
      left: 0,
      right: 0,
      bottom: widget.isVisible ? 0 : -800,
      child: ExcludeFocus(
        excluding: !widget.isVisible,
        child: IgnorePointer(
          ignoring: !widget.isVisible,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Material(
                    elevation: 4,
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: AppDesign.rounded(AppDesign.cardRadius),
                    clipBehavior: Clip.antiAlias,
                    child: _buildContent(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final route = widget.routeProvider;
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.route_rounded,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'route_planner_title'.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      route.isLoading
                          ? 'route_calculating'.tr()
                          : 'route_planner_subtitle'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'close'.tr(),
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  route.cancelInput();
                },
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        if (route.isLoading) const LinearProgressIndicator(minHeight: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: _buildRouteFields(context),
        ),
        if (!route.isLoading && _showOriginSuggestions)
          _RouteSuggestionList(
            suggestions: _originSuggestions,
            onSelect: _selectOrigin,
          ),
        if (!route.isLoading && _showDestSuggestions)
          _RouteSuggestionList(
            suggestions: _destSuggestions,
            onSelect: _selectDestination,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: _buildRadius(context),
        ),
        if (route.errorMessage != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      route.errorMessage!,
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: _buildActions(context),
        ),
      ],
    );
  }

  Widget _buildRouteFields(BuildContext context) {
    final route = widget.routeProvider;
    final theme = Theme.of(context);
    final enabled = !route.isLoading;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Icon(
                  Icons.trip_origin_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              IconButton.filledTonal(
                tooltip: 'route_swap'.tr(),
                onPressed: enabled ? _swap : null,
                icon: const Icon(Icons.swap_vert_rounded, size: 18),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Icon(
                  Icons.place_rounded,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                _RouteSearchField(
                  controller: _originController,
                  focusNode: _originFocus,
                  hint: 'route_origin'.tr(),
                  icon: Icons.trip_origin_rounded,
                  enabled: enabled,
                  isLoading: _originLoading,
                  onChanged: (value) {
                    // Manual edits invalidate the selected suggestion; it must
                    // be picked again for the route to be calculable.
                    route.clearOrigin();
                    _search(value, true);
                  },
                  suffix: IconButton(
                    tooltip: 'route_use_my_location'.tr(),
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    onPressed: enabled ? _useMyLocation : null,
                  ),
                ),
                const SizedBox(height: 10),
                _RouteSearchField(
                  controller: _destController,
                  focusNode: _destFocus,
                  hint: 'route_destination'.tr(),
                  icon: Icons.place_outlined,
                  enabled: enabled,
                  isLoading: _destLoading,
                  onChanged: (value) {
                    route.clearDestination();
                    _search(value, false);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadius(BuildContext context) {
    final route = widget.routeProvider;
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'route_search_radius'.tr(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Chip(
                label: Text('${route.radiusKm.toStringAsFixed(0)} km'),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
          Slider(
            value: route.radiusKm,
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: route.isLoading ? null : route.setRadiusKm,
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final route = widget.routeProvider;
    if (route.isLoading) {
      return FilledButton.icon(
        onPressed: null,
        icon: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text('route_calculating'.tr()),
      );
    }
    return FilledButton.icon(
      onPressed: _canCalculate ? _calculate : null,
      icon: const Icon(Icons.directions_rounded),
      label: Text('route_calculate'.tr()),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    );
  }
}

/// A compact summary shown after a route has been calculated.
class RouteSummaryCard extends StatelessWidget {
  final RouteResult result;
  final int stationCount;
  final VoidCallback onPlanStops;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const RouteSummaryCard({
    super.key,
    required this.result,
    required this.stationCount,
    required this.onPlanStops,
    required this.onEdit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.route_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'route_summary'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'close'.tr(),
                onPressed: onCancel,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _RouteMetric(
                icon: Icons.schedule_rounded,
                label: result.durationFormatted,
              ),
              const SizedBox(width: 20),
              _RouteMetric(
                icon: Icons.straight_rounded,
                label: '${result.distanceKm.toStringAsFixed(1)} km',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'route_stations_found'.tr(args: ['$stationCount']),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onPlanStops,
              icon: const Icon(Icons.local_gas_station_rounded),
              label: Text('route_plan_stops'.tr()),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded),
                  label: Text('route_edit'.tr()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded),
                  label: Text('route_cancel'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteMetric extends StatelessWidget {
  final IconData icon;
  final String label;

  const _RouteMetric({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RouteSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData icon;
  final bool enabled;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final Widget? suffix;

  const _RouteSearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.icon,
    required this.enabled,
    required this.isLoading,
    required this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      onChanged: onChanged,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: isLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (value.text.isEmpty) {
                    return suffix == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: suffix,
                          );
                  }
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ?suffix,
                      IconButton(
                        tooltip: 'close'.tr(),
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _RouteSuggestionList extends StatelessWidget {
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion> onSelect;

  const _RouteSuggestionList({
    required this.suggestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 220),
        child: AppCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: suggestions.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: theme.colorScheme.outlineVariant),
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              return ListTile(
                leading: Icon(
                  Icons.place_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(suggestion.displayName),
                subtitle: Text(
                  suggestion.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => onSelect(suggestion),
              );
            },
          ),
        ),
      ),
    );
  }
}
