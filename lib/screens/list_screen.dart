/// Redesigned list screen with full-screen scrolling and geocoding city search
library;

import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/place_suggestions_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'station_detail_screen.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/bouncing_widget.dart';
import '../widgets/loading_shimmer.dart';

class ListScreenRedesigned extends StatefulWidget {
  final GlobalKey? firstStationCardKey;
  final ScrollController? scrollController;
  const ListScreenRedesigned({
    super.key,
    this.firstStationCardKey,
    this.scrollController,
  });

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
    await provider.applyCityFilterDirect(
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
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final topPad = isLandscape
        ? MediaQuery.of(context).padding.top + 8
        : MediaQuery.of(context).padding.top + 80;

    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return RefreshIndicator(
          edgeOffset: topPad,
          color: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surface,
          onRefresh: () async {
            if (provider.useLocation) {
              await provider.fetchUserLocation();
            }
            await provider.fetchStations();
          },
          child: CustomScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: _buildHeader(context, provider, isLandscape, topPad),
              ),

              // Content
              if ((provider.loadingState == LoadingState.loading ||
                      provider.loadingState == LoadingState.syncing) &&
                  provider.filteredStations.isEmpty)
                SliverFillRemaining(
                  child: _buildSkeletonList(context, isLandscape),
                )
              else if (provider.loadingState == LoadingState.error &&
                  provider.filteredStations.isEmpty)
                SliverFillRemaining(child: _buildErrorState(context, provider))
              else if (provider.filteredStations.isEmpty)
                SliverFillRemaining(child: _buildEmptyState(context))
              else
                _buildStationsList(context, provider, isLandscape),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(120),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    GasStationsProvider provider,
    bool isLandscape,
    double topPad,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(top: topPad, left: 20, right: 20, bottom: 20),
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
                  prefixIcon: BouncingWidget(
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
                      ? BouncingWidget(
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
                        BouncingWidget(
                          onTap: () async {
                            await provider.clearCityFilter();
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

          // Sort options — or shimmer placeholders while loading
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
          ] else if (provider.loadingState == LoadingState.loading ||
              provider.loadingState == LoadingState.syncing) ...[
            const SizedBox(height: 16),
            const ShimmerChipRow(),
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

    return BouncingWidget(
      onTap: () => showFilterSheet(context, provider),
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
                args: [hasFilters ? ' ($activeFilters)' : ''],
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
                  BouncingWidget(
                    onTap: () => provider.clearAllFilters(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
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

    return BouncingWidget(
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

  Widget _buildSkeletonList(BuildContext context, bool isLandscape) {
    if (isLandscape) {
      return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 520,
          mainAxisExtent: 114,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (context, index) =>
            ShimmerCard(index: index, isInGrid: true),
      );
    }
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: 6,
      itemBuilder: (context, index) => ShimmerCard(index: index),
    );
  }

  Widget _buildStationsList(
    BuildContext context,
    GasStationsProvider provider,
    bool isLandscape,
  ) {
    final stations = provider.filteredStations;

    if (isLandscape) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 520,
            mainAxisExtent: 114,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final station = stations[index];
            final priceCategory = provider.getCategoryForStation(station);
            return _StationCard(
              key: index == 0 ? widget.firstStationCardKey : null,
              station: station,
              fuelType: provider.selectedFuelType,
              priceCategory: priceCategory,
              isInGrid: true,
              onTap: () => _navigateToDetail(context, station),
            );
          }, childCount: stations.length),
        ),
      );
    }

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
                onPressed: () async {
                  await provider.clearCityFilter();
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
            if (provider.retryCountdown > 0) ...[
              const SizedBox(height: 16),
              Text(
                'retry_countdown'.tr(
                  args: [provider.retryCountdown.toString()],
                ),
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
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
  final bool isInGrid;

  const _StationCard({
    super.key,
    required this.station,
    required this.fuelType,
    required this.priceCategory,
    required this.onTap,
    this.isInGrid = false,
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
    final provider = context.watch<GasStationsProvider>();
    final originalPrice = station.getPrice(fuelType);
    final discountedPrice = provider.getDiscountedPrice(station, fuelType);
    final isDiscounted = provider.isDiscounted(station, fuelType);
    final logoUrl = BrandService().getLogoUrl(
      station.name,
      countryCode: station.country.code,
    );

    return BouncingWidget(
      onTap: onTap,
      scaleFactor: 0.98,
      child: Container(
        margin: isInGrid
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: isInGrid
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : const EdgeInsets.all(16),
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
                        errorListener: (_) {},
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
                  Text(
                    station.locality.isNotEmpty ? station.locality : ' ',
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
                // Compact price badge
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDiscounted
                        ? const Color(0xFFB3D4F5).withAlpha(
                            theme.brightness == Brightness.dark ? 40 : 80,
                          )
                        : priceColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(10),
                    border: isDiscounted
                        ? Border.all(
                            color: const Color(0xFF90C0ED).withAlpha(
                              theme.brightness == Brightness.dark ? 60 : 120,
                            ),
                            width: 1,
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Price row: strikethrough (if discounted) + current price
                      if (isDiscounted && originalPrice != null)
                        Text(
                          originalPrice.toStringAsFixed(3),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(
                              120,
                            ),
                            fontWeight: FontWeight.w400,
                            fontSize: 10,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: theme.colorScheme.onSurfaceVariant
                                .withAlpha(120),
                          ),
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            (isDiscounted ? discountedPrice : originalPrice)
                                    ?.toStringAsFixed(3) ??
                                '-',
                            style: TextStyle(
                              color: isDiscounted
                                  ? (theme.brightness == Brightness.dark
                                        ? const Color(0xFF90C0ED)
                                        : const Color(0xFF2C72B8))
                                  : priceColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        station.country.priceUnit,
                        style: TextStyle(
                          color: isDiscounted
                              ? (theme.brightness == Brightness.dark
                                    ? const Color(0xFF90C0ED).withAlpha(160)
                                    : const Color(0xFF2C72B8).withAlpha(160))
                              : priceColor.withAlpha(179),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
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
                              size: 18,
                            ),
                          ),
                        );
                      },
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.outline,
                      size: 18,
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
