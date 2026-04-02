/// Redesigned list screen with full-screen scrolling and geocoding city search
library;

import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/place_suggestions_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'station_detail_screen.dart';

class ListScreenRedesigned extends StatefulWidget {
  final GlobalKey? firstStationCardKey;
  final ScrollController? scrollController;
  const ListScreenRedesigned({super.key, this.firstStationCardKey, this.scrollController});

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
      width:
          MediaQuery.of(context).size.width -
          40, // matches 20px padding each side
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
                  label: 'search_prefix'.tr(
                    args: [_searchController.text.trim()],
                  ),
                  onTap: () =>
                      _triggerCitySearch(context.read<GasStationsProvider>()),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            Icon(icon, size: 18, color: theme.colorScheme.primary),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
          controller: widget.scrollController,
          slivers: [
            // Header
            SliverToBoxAdapter(child: _buildHeader(context, provider)),

            // Content
            if ((provider.loadingState == LoadingState.loading ||
                    provider.loadingState == LoadingState.syncing) &&
                provider.filteredStations.isEmpty)
              SliverFillRemaining(child: _buildSkeletonList(context))
            else if (provider.loadingState == LoadingState.error &&
                provider.filteredStations.isEmpty)
              SliverFillRemaining(child: _buildErrorState(context, provider))
            else if (provider.filteredStations.isEmpty)
              SliverFillRemaining(child: _buildEmptyState(context))
            else
              _buildStationsList(context, provider),

            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.textScalerOf(context).scale(120),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GasStationsProvider provider) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        top:
            MediaQuery.of(context).padding.top +
            80, // Increased to account for fixed top bar
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  hintText: 'search_hint'.tr(),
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
                        const SizedBox(width: 6),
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
              ],
            ),
          ],

          // Radius slider — shown when city filter OR user location is active
          if (provider.hasCityFilter || provider.hasLocation) ...[
            const SizedBox(height: 8),
            _buildRadiusSlider(context, provider),
          ],

          // Sort options
          if (provider.stations.isNotEmpty) ...[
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
                    'price'.tr(),
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.distance,
                    Icons.near_me,
                    'distance'.tr(),
                    enabled: provider.hasLocation || provider.hasCityFilter,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.combined,
                    Icons.balance,
                    'combined'.tr(),
                    enabled: provider.hasLocation || provider.hasCityFilter,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    GasStationsProvider provider,
  ) {
    final theme = Theme.of(context);
    final activeFilters = provider.activeAdditionalFiltersCount;
    final hasFilters = activeFilters > 0;
    final color = hasFilters
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;
    final bgColor = hasFilters
        ? theme.colorScheme.primary
        : theme.colorScheme.surface;

    return GestureDetector(
      onTap: () => _showFilterSheet(context, provider),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: hasFilters
              ? null
              : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune_rounded, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              'filters_button'.tr(
                args: [
                  hasFilters ? ' ($activeFilters)' : '',
                ],
              ),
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

  Widget _buildRadiusSlider(
    BuildContext context,
    GasStationsProvider provider,
  ) {
    final theme = Theme.of(context);
    final radius = provider.searchRadiusKm;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(
                  Icons.radar_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  'search_radius_label'.tr(args: [radius.toStringAsFixed(0)]),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (provider.activeAdditionalFiltersCount > 0 ||
                    (provider.searchRadiusKm - 30.0).abs() > 0.1)
                  TextButton(
                    onPressed: () => provider.clearAllFilters(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'reset_filters'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Slider(
            value: radius,
            min: 5,
            max: 100,
            divisions: 19,
            // Sin divisions para un diseño limpio e ininterrumpido a lo M3
            onChanged: (v) => provider.setSearchRadius(v),
          ),
        ],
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

  Widget _buildSkeletonList(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withAlpha(100),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );
      },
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
        final priceCategory = provider.getCategoryForStation(station);

        return _StationCard(
          key: index == 0 ? widget.firstStationCardKey : null,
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
              'no_stations_found'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCityFilter
                  ? 'no_stations_city_filter'.tr(
                      args: [
                        provider.searchRadiusKm.toStringAsFixed(0),
                        provider.cityFilterName ?? "",
                      ],
                    )
                  : 'no_stations_empty'.tr(),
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
                label: Text('clear_city_filter'.tr()),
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
              'load_error'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'unexpected_error'.tr(),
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
              label: Text('retry'.tr()),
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
    super.key,
    required this.station,
    required this.fuelType,
    required this.priceCategory,
    required this.onTap,
  });

  Color get priceColor {
    switch (priceCategory) {
      case PriceCategory.excellent:
        return AppColors.priceExcellent;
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
    final logoUrl = BrandService().getLogoUrl(station.name);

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
            // Brand logo (left)
            SizedBox(
              width: 48,
              height: 48,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: logoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: logoUrl,
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => Icon(
                          Icons.local_gas_station_rounded,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withAlpha(100),
                          size: 32,
                        ),
                      )
                    : Icon(
                        Icons.local_gas_station_rounded,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant.withAlpha(100),
                        size: 32,
                      ),
              ),
            ),
            const SizedBox(width: 14),

            // Info (middle)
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
                  const SizedBox(height: 2),
                  if (station.locality.isNotEmpty)
                    Text(
                      station.locality,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 5),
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

            // Price + heart + chevron (right)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Price badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: priceColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        price?.toStringAsFixed(3) ?? '-',
                        style: TextStyle(
                          color: priceColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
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
                const SizedBox(height: 6),
                // Heart + chevron row
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Consumer<GasStationsProvider>(
                      builder: (context, provider, _) {
                        final isFav = provider.isFavorite(station.id);
                        return GestureDetector(
                          onTap: () => provider.toggleFavorite(station.id),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              color: isFav
                                  ? Colors.red
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                        );
                      },
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.outline,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  // Local state for the price slider before it is committed or applied instantly
  double? _localMinPrice;
  double? _localMaxPrice;
  bool _sliderInitialized = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<GasStationsProvider>();

    final minAvail = provider.globalMinPriceAvailable;
    final maxAvail = provider.globalMaxPriceAvailable;

    if (!_sliderInitialized) {
      _localMinPrice = provider.minPriceFilter ?? minAvail;
      _localMaxPrice = provider.maxPriceFilter ?? maxAvail;
      // Clamp to bounds in case of cached oddities
      if (_localMinPrice! < minAvail) _localMinPrice = minAvail;
      if (_localMaxPrice! > maxAvail) _localMaxPrice = maxAvail;
      if (_localMinPrice! > _localMaxPrice!) _localMinPrice = _localMaxPrice;
      _sliderInitialized = true;
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'filters_title'.tr(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (provider.activeAdditionalFiltersCount > 0)
                  TextButton(
                    onPressed: () {
                      provider.clearAllFilters();
                      setState(() {
                        _sliderInitialized = false;
                      });
                    },
                    child: Text(
                      'clear_filters'.tr(),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),

          // Scrollable Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Opciones Adicionales ---
                  Text(
                    'search_options'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withAlpha(100),
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          title: Text(
                            'hide_cooperatives'.tr(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            'hide_cooperatives_desc'.tr(),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          value: provider.hideCooperatives,
                          onChanged: (val) => provider.setHideCooperatives(val),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: theme.colorScheme.outlineVariant.withAlpha(100),
                        ),
                        SwitchListTile.adaptive(
                          title: Text(
                            'open_24h'.tr(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            'open_24h_desc'.tr(),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          value: provider.isOpen24h,
                          onChanged: (val) => provider.setIsOpen24h(val),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // --- Precio ---
                  Text(
                    'price_range'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (minAvail < maxAvail)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withAlpha(100),
                        ),
                      ),
                      child: Column(
                        children: [
                          RangeSlider(
                            values: RangeValues(_localMinPrice!, _localMaxPrice!),
                            min: minAvail,
                            max: maxAvail,
                            divisions: 100,
                            labels: RangeLabels(
                              _localMinPrice!.toStringAsFixed(3),
                              _localMaxPrice!.toStringAsFixed(3),
                            ),
                            onChanged: (values) {
                              setState(() {
                                _localMinPrice = values.start;
                                _localMaxPrice = values.end;
                              });
                            },
                            onChangeEnd: (values) {
                              // Solo aplicamos el filtro cuando el usuario suelta el slider
                              final isDefault = (values.start == minAvail && values.end == maxAvail);
                              provider.setPriceRange(
                                isDefault ? null : values.start,
                                isDefault ? null : values.end,
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  minAvail.toStringAsFixed(3),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  maxAvail.toStringAsFixed(3),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'not_enough_price_data'.tr(),
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 28),

                  // --- Marcas ---
                  Text(
                    'brands_title'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer<GasStationsProvider>(
                    builder: (context, prov, _) {
                      final available = prov.availableBrands;
                      if (available.isEmpty) {
                        return Text(
                          'no_brands_available'.tr(),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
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
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? theme.colorScheme.onPrimaryContainer
                                  : theme.colorScheme.onSurface,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.transparent
                                    : theme.colorScheme.outlineVariant,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            padding: EdgeInsets.only(
              top: 16,
              left: 24,
              right: 24,
              bottom: MediaQuery.of(context).padding.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  offset: const Offset(0, -4),
                  blurRadius: 12,
                ),
              ],
            ),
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
              child: Text(
                'apply_filters'.tr(),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
