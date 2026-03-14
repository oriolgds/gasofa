/// Redesigned list screen with full-screen scrolling and geocoding city search
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/place_suggestions_service.dart';
import '../services/update_service.dart';
import 'station_detail_screen.dart';

class ListScreenRedesigned extends StatefulWidget {
  const ListScreenRedesigned({super.key});

  @override
  State<ListScreenRedesigned> createState() => _ListScreenRedesignedState();
}

class _ListScreenRedesignedState extends State<ListScreenRedesigned> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  final PlaceSuggestionsService _suggestionsService = PlaceSuggestionsService();

  OverlayEntry? _overlayEntry;
  List<PlaceSuggestion> _suggestions = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    _searchController.addListener(_onSearchTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode.removeListener(_onFocusChange);
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // Small delay so tap-on-suggestion registers before overlay disappears
      Future.delayed(const Duration(milliseconds: 150), _removeOverlay);
    }
  }

  void _onSearchTextChanged() {
    final query = _searchController.text;
    // Live name filter
    context.read<GasStationsProvider>().setSearchQuery(query);

    _debounce?.cancel();
    if (query.trim().isEmpty) {
      _removeOverlay();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final results = await _suggestionsService.getSuggestions(query);
      if (!mounted) return;
      if (_searchController.text.trim().isEmpty) return;
      setState(() => _suggestions = results);
      if (_focusNode.hasFocus && query.trim().isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _showOverlay() {
    _removeOverlay();
    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(builder: (ctx) => _buildOverlay(ctx));
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() {});
  }

  Widget _buildOverlay(BuildContext ctx) {
    final theme = Theme.of(context);
    return Positioned(
      width: MediaQuery.of(context).size.width - 40, // matches 20px padding each side
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 52), // just below the search bar
        child: Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(14),
          color: theme.colorScheme.surface,
          shadowColor: Colors.black.withAlpha(40),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // First option: Exact text search
                _buildSuggestionItem(
                  theme,
                  icon: Icons.search_rounded,
                  label: 'Buscar: "${_searchController.text.trim()}"',
                  onTap: () => _triggerCitySearch(context.read<GasStationsProvider>()),
                  showBorder: _suggestions.isNotEmpty,
                ),
                // Nominatim suggestions
                ..._suggestions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final s = entry.value;
                  return _buildSuggestionItem(
                    theme,
                    icon: Icons.location_on_outlined,
                    label: s.displayName,
                    onTap: () => _selectSuggestion(s),
                    showBorder: i < _suggestions.length - 1,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionItem(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool showBorder,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          border: showBorder
              ? Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outlineVariant.withAlpha(80),
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.north_west_rounded,
              size: 14,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(120),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectSuggestion(PlaceSuggestion suggestion) async {
    _removeOverlay();
    _searchController.clear();
    _focusNode.unfocus();
    final provider = context.read<GasStationsProvider>();
    provider.setSearchQuery('');
    // Coordinates are already known from Nominatim — apply directly, no re-geocoding
    provider.applyCityFilterDirect(
      lat: suggestion.lat,
      lng: suggestion.lng,
      displayName: suggestion.displayName,
    );
  }

  Future<void> _triggerCitySearch(GasStationsProvider provider) async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    _removeOverlay();
    _focusNode.unfocus();
    final error = await provider.searchByCity(query);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: AppColors.priceHigh,
        ),
      );
    } else if (error == null && mounted) {
      _searchController.clear();
      provider.setSearchQuery('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader(context, provider)),

            // Content
            if (provider.loadingState == LoadingState.loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.loadingState == LoadingState.error)
              SliverFillRemaining(child: _buildErrorState(context, provider))
            else if (provider.filteredStations.isEmpty)
              SliverFillRemaining(child: _buildEmptyState(context))
            else
              _buildStationsList(context, provider),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GasStationsProvider provider) {
    final theme = Theme.of(context);
    final updateService = context.watch<UpdateService>();
    final updateAvailable = updateService.updateAvailable;

    final stations = provider.filteredStations;
    final cheapest = stations.isNotEmpty
        ? stations.reduce(
            (a, b) =>
                (a.getPrice(provider.selectedFuelType) ?? double.infinity) <
                    (b.getPrice(provider.selectedFuelType) ?? double.infinity)
                ? a
                : b,
          )
        : null;

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 80, // Increased to account for fixed top bar
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (updateAvailable)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GestureDetector(
                onTap: () => updateService.startFlexibleUpdate(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.priceGood.withAlpha(40),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.priceGood.withAlpha(80)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.system_update_rounded, size: 18, color: AppColors.priceGood),
                      SizedBox(width: 8),
                      Text(
                        'Actualización disponible',
                        style: TextStyle(
                          color: AppColors.priceGood,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Search bar
          const SizedBox(height: 16),
          CompositedTransformTarget(
            link: _layerLink,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(
                      theme.brightness == Brightness.dark ? 25 : 8,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.search,
                // onChanged is handled by the controller listener (_onSearchTextChanged)
                onSubmitted: (_) => _triggerCitySearch(provider),
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Nombre o ciudad...',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant.withAlpha(150),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  // Left: magnifier (tappable → city search)
                  prefixIcon: GestureDetector(
                    onTap: () => _triggerCitySearch(provider),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(
                        Icons.search_rounded,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 42),
                  // Right: spinner while geocoding, else clear button
                  suffixIcon: provider.isGeocodingLoading
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _searchController.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                _removeOverlay();
                                provider.setSearchQuery('');
                              },
                              child: Icon(
                                Icons.close_rounded,
                                color: theme.colorScheme.onSurfaceVariant,
                                size: 18,
                              ),
                            )
                          : null,
                ),
              ),
            ),
          ),

          // City filter chip — shown when a geo-filter is active
          if (provider.hasCityFilter) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 15,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            provider.cityFilterName ?? '',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '· 30 km',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer
                                .withAlpha(180),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            provider.clearCityFilter();
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                          child: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${provider.filteredStations.length} gasolineras',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],

          if (cheapest != null) ...[
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => _navigateToDetail(context, cheapest),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.priceGood.withAlpha(40),
                      AppColors.priceGood.withAlpha(10),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.priceGood.withAlpha(80),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.priceGood.withAlpha(20),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Hero(
                      tag: 'icon_${cheapest.id}',
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(30),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.local_offer_rounded,
                          color: AppColors.priceGood,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.priceGood,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'LA MÁS BARATA',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cheapest.name,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Hero(
                      tag: 'price_${cheapest.id}',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              cheapest
                                      .getPrice(provider.selectedFuelType)
                                      ?.toStringAsFixed(3) ??
                                  '-',
                              style: TextStyle(
                                color: AppColors.priceGood,
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              '€/L',
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.priceGood.withAlpha(150),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Sort options
          if (stations.isNotEmpty) ...[
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton(context, provider),
                  const SizedBox(width: 8),
                  Container(
                    width: 1,
                    height: 24,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.price,
                    Icons.euro,
                    'Precio',
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.distance,
                    Icons.near_me,
                    'Distancia',
                    enabled: provider.hasLocation,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.combined,
                    Icons.balance,
                    'Combinado',
                    enabled: provider.hasLocation,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context, GasStationsProvider provider) {
    final theme = Theme.of(context);
    final hasFilters = provider.selectedBrands.isNotEmpty;
    final color = hasFilters ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    final bgColor = hasFilters ? theme.colorScheme.primary : theme.colorScheme.surface;

    return GestureDetector(
      onTap: () => _showFilterSheet(context, provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: hasFilters ? null : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune_rounded, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              'Filtros${hasFilters ? ' (${provider.selectedBrands.length})' : ''}',
              style: TextStyle(
                color: color,
                fontWeight: hasFilters ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context, GasStationsProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ChangeNotifierProvider.value(
        value: provider,
        child: const _FilterSheet(),
      ),
    );
  }

  /// Helper kept as non-static because it now accesses [_triggerCitySearch]
  Widget _buildSortChip(
    BuildContext context,
    GasStationsProvider provider,
    SortMode mode,
    IconData icon,
    String label, {
    bool enabled = true,
  }) {
    final theme = Theme.of(context);
    final isSelected = provider.sortMode == mode;
    final color = !enabled
        ? theme.colorScheme.onSurfaceVariant.withAlpha(120)
        : isSelected
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;

    return GestureDetector(
      onTap: enabled ? () => provider.setSortMode(mode) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? null
              : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStationsList(
    BuildContext context,
    GasStationsProvider provider,
  ) {
    final stations = provider.filteredStations;

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final station = stations[index];
        final price = station.getPrice(provider.selectedFuelType);
        final priceCategory = provider.getCategoryForPrice(price);

        return _StationCard(
          station: station,
          fuelType: provider.selectedFuelType,
          priceCategory: priceCategory,
          onTap: () => _navigateToDetail(context, station),
        );
      }, childCount: stations.length),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.read<GasStationsProvider>();
    final isCityFilter = provider.hasCityFilter;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCityFilter
                    ? Icons.location_off_outlined
                    : Icons.local_gas_station_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant.withAlpha(150),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No hay gasolineras',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCityFilter
                  ? 'No hay gasolineras en un radio de 30 km de ${provider.cityFilterName ?? "esta ciudad"}'
                  : 'Cambia el tipo de combustible o espera mientras cargamos los datos',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            if (isCityFilter) ...[ 
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  provider.clearCityFilter();
                },
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Quitar filtro de ciudad'),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, GasStationsProvider provider) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.priceHigh.withAlpha(26),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.priceHigh,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Error al cargar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'Ocurrió un error inesperado',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => provider.fetchStations(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, GasStation station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StationDetailScreen(station: station),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  final GasStation station;
  final dynamic fuelType;
  final PriceCategory priceCategory;
  final VoidCallback onTap;

  const _StationCard({
    required this.station,
    required this.fuelType,
    required this.priceCategory,
    required this.onTap,
  });

  Color get priceColor {
    switch (priceCategory) {
      case PriceCategory.low:
        return AppColors.priceGood;
      case PriceCategory.medium:
        return AppColors.priceMedium;
      case PriceCategory.high:
        return AppColors.priceHigh;
      case PriceCategory.unknown:
        return AppColors.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = station.getPrice(fuelType);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(
                theme.brightness == Brightness.dark ? 25 : 8,
              ),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Price badge
            Container(
              width: 65,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: priceColor.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    price?.toStringAsFixed(3) ?? '-',
                    style: TextStyle(
                      color: priceColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    '€/L',
                    style: TextStyle(
                      color: priceColor.withAlpha(179),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    station.address,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (station.distanceKm != null) ...[
                        Icon(
                          Icons.near_me_rounded,
                          size: 14,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          station.distanceFormatted,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          station.schedule,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Favorite & Arrow
            Consumer<GasStationsProvider>(
              builder: (context, provider, _) {
                final isFav = provider.isFavorite(station.id);
                return GestureDetector(
                  onTap: () {
                    provider.toggleFavorite(station.id);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 8.0,
                    ),
                    child: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      color: isFav
                          ? Colors.red
                          : theme.colorScheme.onSurfaceVariant,
                      size: 24,
                    ),
                  ),
                );
              },
            ),
            Icon(Icons.chevron_right_rounded, color: theme.colorScheme.outline),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filtros',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Marcas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<GasStationsProvider>(
            builder: (context, prov, _) {
              final available = prov.availableBrands;
              if (available.isEmpty) {
                return const Text('No hay marcas disponibles en esta zona');
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: available.map((brand) {
                  final isSelected = prov.selectedBrands.contains(brand);
                  return FilterChip(
                    label: Text(brand),
                    selected: isSelected,
                    onSelected: (_) => prov.toggleBrandFilter(brand),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                    selectedColor: theme.colorScheme.primaryContainer,
                    checkmarkColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : theme.colorScheme.outlineVariant,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Aplicar filtros', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
