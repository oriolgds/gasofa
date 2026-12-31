/// Station list with live search, city suggestions, filters and sorting.
library;

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../config/design_tokens.dart';
import '../models/fuel_type.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/place_suggestions_service.dart';
import '../widgets/app_ui.dart';
import '../widgets/bouncing_widget.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/loading_shimmer.dart';
import 'station_detail_screen.dart';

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
      // Let a suggestion tap register before removing the overlay.
      Future.delayed(const Duration(milliseconds: 150), _removeOverlay);
    }
  }

  void _onSearchTextChanged() {
    final query = _searchController.text;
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
      width: MediaQuery.sizeOf(context).width - AppDesign.screenPadding * 2,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 56),
        child: Material(
          elevation: 3,
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          color: theme.colorScheme.surfaceContainerHigh,
          shadowColor: theme.colorScheme.shadow,
          child: ClipRRect(
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                ..._suggestions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final suggestion = entry.value;
                  return _buildSuggestionItem(
                    theme,
                    icon: Icons.location_on_outlined,
                    label: suggestion.displayName,
                    onTap: () => _selectSuggestion(suggestion),
                    showBorder: index < _suggestions.length - 1,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.north_west_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (showBorder)
            Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
        ],
      ),
    );
  }

  Future<void> _selectSuggestion(PlaceSuggestion suggestion) async {
    _removeOverlay();
    _searchController.clear();
    _focusNode.unfocus();
    final provider = context.read<GasStationsProvider>();
    provider.setSearchQuery('');
    // Coordinates are already known from Nominatim; apply them directly.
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
          content: Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.onError),
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          backgroundColor: Theme.of(context).colorScheme.error,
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
    final isLandscape =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;

    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return RefreshIndicator(
          edgeOffset: AppDesign.screenPadding,
          color: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surfaceContainerHigh,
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
              SliverToBoxAdapter(
                child: _buildHeader(context, provider, isLandscape),
              ),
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
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        isLandscape ? 12 : AppDesign.screenPadding,
        AppDesign.screenPadding,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CompositedTransformTarget(
            link: _layerLink,
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _triggerCitySearch(provider),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'search_hint'.tr(),
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                prefixIcon: IconButton(
                  onPressed: () => _triggerCitySearch(provider),
                  icon: Icon(Icons.search_rounded, color: colorScheme.primary),
                ),
                suffixIcon: provider.isGeocodingLoading
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.primary,
                          ),
                        ),
                      )
                    : _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _removeOverlay();
                          provider.setSearchQuery('');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  borderSide: BorderSide(color: colorScheme.primary, width: 2),
                ),
              ),
            ),
          ),
          if (provider.hasCityFilter) ...[
            const SizedBox(height: 12),
            InputChip(
              avatar: Icon(
                Icons.location_on_rounded,
                size: 18,
                color: colorScheme.onPrimaryContainer,
              ),
              label: Text(
                provider.cityFilterName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onDeleted: () async {
                await provider.clearCityFilter();
                _searchController.clear();
                provider.setSearchQuery('');
              },
              deleteIcon: Icon(
                Icons.close_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
              backgroundColor: colorScheme.primaryContainer,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: AppDesign.rounded(AppDesign.chipRadius),
              ),
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (provider.hasCityFilter || provider.hasLocation) ...[
            const SizedBox(height: 12),
            _buildRadiusSlider(context, provider),
          ],
          if (provider.stations.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton(context, provider),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.price,
                    Icons.euro_rounded,
                    'price'.tr(),
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.distance,
                    Icons.near_me_rounded,
                    'distance'.tr(),
                    enabled: provider.hasLocation || provider.hasCityFilter,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.combined,
                    Icons.balance_rounded,
                    'combined'.tr(),
                    enabled: provider.hasLocation || provider.hasCityFilter,
                  ),
                ],
              ),
            ),
          ] else if (provider.loadingState == LoadingState.loading ||
              provider.loadingState == LoadingState.syncing) ...[
            const SizedBox(height: 12),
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

    return FilterChip(
      onSelected: (_) => showFilterSheet(context, provider),
      selected: hasFilters,
      avatar: Icon(
        Icons.tune_rounded,
        size: 18,
        color: hasFilters
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
      label: Text(
        'filters_button'.tr(args: [hasFilters ? ' ($activeFilters)' : '']),
      ),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      selectedColor: theme.colorScheme.primaryContainer,
      side: BorderSide(color: theme.colorScheme.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: hasFilters
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurface,
        fontWeight: hasFilters ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }

  Widget _buildRadiusSlider(
    BuildContext context,
    GasStationsProvider provider,
  ) {
    final theme = Theme.of(context);
    final radius = provider.searchRadiusKm;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.radar_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'search_radius_label'.tr(args: [radius.toStringAsFixed(0)]),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (provider.activeAdditionalFiltersCount > 0 ||
                  (provider.searchRadiusKm - 30.0).abs() > 0.1)
                TextButton(
                  onPressed: provider.clearAllFilters,
                  child: Text('reset_filters'.tr()),
                ),
            ],
          ),
          Slider(
            value: radius,
            min: 5,
            max: 100,
            divisions: 19,
            onChanged: provider.setSearchRadius,
          ),
        ],
      ),
    );
  }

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

    return ChoiceChip(
      selected: isSelected,
      onSelected: enabled ? (_) => provider.setSortMode(mode) : null,
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected
            ? theme.colorScheme.onPrimary
            : enabled
            ? theme.colorScheme.onSurfaceVariant
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
      ),
      label: Text(label),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      selectedColor: theme.colorScheme.primary,
      side: BorderSide(color: theme.colorScheme.outlineVariant),
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: isSelected
            ? theme.colorScheme.onPrimary
            : enabled
            ? theme.colorScheme.onSurface
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }

  Widget _buildSkeletonList(BuildContext context, bool isLandscape) {
    if (isLandscape) {
      return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 520,
          mainAxisExtent: 148,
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
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      itemCount: 6,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShimmerCard(index: index, isInGrid: true),
      ),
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
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 520,
            mainAxisExtent: 148,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final station = stations[index];
            return _StationCard(
              key: index == 0 ? widget.firstStationCardKey : null,
              station: station,
              fuelType: provider.selectedFuelType,
              priceCategory: provider.getCategoryForStation(station),
              isInGrid: true,
              onTap: () => _navigateToDetail(context, station),
            );
          }, childCount: stations.length),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final station = stations[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _StationCard(
              key: index == 0 ? widget.firstStationCardKey : null,
              station: station,
              fuelType: provider.selectedFuelType,
              priceCategory: provider.getCategoryForStation(station),
              onTap: () => _navigateToDetail(context, station),
            ),
          );
        }, childCount: stations.length),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final provider = context.read<GasStationsProvider>();
    final isCityFilter = provider.hasCityFilter;

    return EmptyState(
      icon: isCityFilter
          ? Icons.location_off_outlined
          : Icons.local_gas_station_outlined,
      title: 'no_stations_found'.tr(),
      message: isCityFilter
          ? 'no_stations_city_filter'.tr(
              args: [
                provider.searchRadiusKm.toStringAsFixed(0),
                provider.cityFilterName ?? '',
              ],
            )
          : 'no_stations_empty'.tr(),
      action: isCityFilter
          ? FilledButton.icon(
              onPressed: () async => provider.clearCityFilter(),
              icon: const Icon(Icons.close_rounded),
              label: Text('clear_city_filter'.tr()),
            )
          : null,
    );
  }

  Widget _buildErrorState(BuildContext context, GasStationsProvider provider) {
    final theme = Theme.of(context);
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: 'load_error'.tr(),
      message: provider.errorMessage ?? 'unexpected_error'.tr(),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.retryCountdown > 0) ...[
            Text(
              'retry_countdown'.tr(args: [provider.retryCountdown.toString()]),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: provider.fetchStations,
            icon: const Icon(Icons.refresh_rounded),
            label: Text('retry'.tr()),
          ),
        ],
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
  final FuelType fuelType;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<GasStationsProvider>();
    final originalPrice = station.getPrice(fuelType);
    final discountedPrice = provider.getDiscountedPrice(station, fuelType);
    final isDiscounted = provider.isDiscounted(station, fuelType);
    final logoUrl = BrandService().getLogoUrl(
      station.name,
      countryCode: station.country.code,
    );
    final priceColor = switch (priceCategory) {
      PriceCategory.excellent => AppColors.priceExcellent,
      PriceCategory.low => AppColors.priceGood,
      PriceCategory.medium => AppColors.priceMedium,
      PriceCategory.high => AppColors.priceHigh,
      PriceCategory.unknown => colorScheme.onSurfaceVariant,
    };
    final displayPrice = isDiscounted ? discountedPrice : originalPrice;

    return BouncingWidget(
      onTap: onTap,
      scaleFactor: 0.98,
      child: AppCard(
        padding: EdgeInsets.all(isInGrid ? 14 : 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
              child: logoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: logoUrl,
                      fit: BoxFit.contain,
                      errorListener: (_) {},
                      errorWidget: (_, _, _) => Icon(
                        Icons.local_gas_station_rounded,
                        color: colorScheme.onSurfaceVariant,
                        size: 28,
                      ),
                    )
                  : Icon(
                      Icons.local_gas_station_rounded,
                      color: colorScheme.onSurfaceVariant,
                      size: 28,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    station.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    station.locality.isNotEmpty
                        ? station.locality
                        : station.address,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        station.distanceKm != null
                            ? Icons.near_me_rounded
                            : Icons.schedule_rounded,
                        size: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            if (station.distanceKm != null)
                              station.distanceFormatted,
                            station.schedule,
                          ].where((value) => value.isNotEmpty).join(' • '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: AppDesign.shortAnimation,
              constraints: const BoxConstraints(minWidth: 88),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDiscounted
                    ? colorScheme.primaryContainer
                    : priceColor.withValues(alpha: 0.12),
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                border: Border.all(
                  color: isDiscounted
                      ? colorScheme.primary
                      : priceColor.withValues(alpha: 0.28),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isDiscounted && originalPrice != null)
                    Text(
                      originalPrice.toStringAsFixed(3),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    displayPrice?.toStringAsFixed(3) ?? '-',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isDiscounted
                          ? colorScheme.onPrimaryContainer
                          : priceColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    station.country.priceUnit,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isDiscounted
                          ? colorScheme.onPrimaryContainer
                          : priceColor,
                    ),
                  ),
                ],
              ),
            ),
            Consumer<GasStationsProvider>(
              builder: (context, provider, _) {
                final isFavorite = provider.isFavorite(station.id);
                return IconButton(
                  onPressed: () => provider.toggleFavorite(station.id),
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: isFavorite
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  padding: EdgeInsets.zero,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
