/// Favorite stations with the same sorting and station actions as the list.
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/constants.dart';
import '../config/design_tokens.dart';
import '../models/discount_applier.dart';
import '../models/fuel_type.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/user_discounts_provider.dart';
import '../services/brand_service.dart';
import '../widgets/app_ui.dart';
import '../widgets/bouncing_widget.dart';
import '../widgets/loading_shimmer.dart';
import 'station_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final bool isActive;

  const FavoritesScreen({super.key, this.isActive = false});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<GasStation>? _localList;
  SortMode? _lastSortMode;
  dynamic _lastFuelType;
  Set<String>? _lastFavoriteIds;
  Position? _lastPosition;

  @override
  void didUpdateWidget(FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && oldWidget.isActive) {
      _localList = null;
      _lastFavoriteIds = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;

    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        final currentIds = provider.favoriteStationIds;
        final favoritesChanged =
            _lastFavoriteIds == null ||
            _lastFavoriteIds!.length != currentIds.length ||
            currentIds.any((id) => !_lastFavoriteIds!.contains(id)) ||
            _lastFavoriteIds!.any((id) => !currentIds.contains(id));

        final needsRefresh =
            _localList == null ||
            _lastSortMode != provider.sortMode ||
            _lastFuelType != provider.selectedFuelType ||
            _lastPosition != provider.userPosition ||
            favoritesChanged;

        if (needsRefresh) {
          _localList = List.from(provider.favoriteStations);
          _lastSortMode = provider.sortMode;
          _lastFuelType = provider.selectedFuelType;
          _lastFavoriteIds = Set.from(currentIds);
          _lastPosition = provider.userPosition;
        } else {
          _lastFavoriteIds = Set.from(currentIds);
        }

        final isLoading =
            (provider.loadingState == LoadingState.loading ||
                provider.loadingState == LoadingState.syncing) &&
            provider.favoriteStationIds.isNotEmpty &&
            _localList!.isEmpty;
        final theme = Theme.of(context);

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
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (_localList!.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildSortHeader(context, provider, isLandscape),
                ),
              if (isLoading)
                SliverFillRemaining(child: _buildSkeletonList(context))
              else if (_localList!.isEmpty)
                SliverFillRemaining(child: _buildEmptyState(context))
              else
                _buildStationsList(context, provider, _localList!, isLandscape),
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

  Widget _buildSortHeader(
    BuildContext context,
    GasStationsProvider provider,
    bool isLandscape,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        isLandscape ? 12 : AppDesign.screenPadding,
        AppDesign.screenPadding,
        8,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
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
              enabled: provider.hasLocation,
            ),
            const SizedBox(width: 8),
            _buildSortChip(
              context,
              provider,
              SortMode.combined,
              Icons.balance_rounded,
              'combined'.tr(),
              enabled: provider.hasLocation,
            ),
          ],
        ),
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
    final disabledColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.38,
    );

    return ChoiceChip(
      selected: isSelected,
      showCheckmark: false,
      onSelected: enabled ? (_) => provider.setSortMode(mode) : null,
      avatar: Icon(
        icon,
        size: 18,
        color: isSelected
            ? theme.colorScheme.onPrimary
            : enabled
            ? theme.colorScheme.onSurfaceVariant
            : disabledColor,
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
            : disabledColor,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }

  Widget _buildSkeletonList(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      itemCount: 4,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShimmerCard(index: index, isInGrid: true),
      ),
    );
  }

  Widget _buildStationsList(
    BuildContext context,
    GasStationsProvider provider,
    List<GasStation> stations,
    bool isLandscape,
  ) {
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
            return _FavoriteStationCard(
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
            child: _FavoriteStationCard(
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
    return EmptyState(
      icon: Icons.favorite_outline_rounded,
      title: 'no_favorites_yet'.tr(),
      message: 'favorites_hint'.tr(),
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

class _FavoriteStationCard extends StatelessWidget {
  final GasStation station;
  final FuelType fuelType;
  final PriceCategory priceCategory;
  final VoidCallback onTap;
  final bool isInGrid;

  const _FavoriteStationCard({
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
    final price = station.getPrice(fuelType);
    final userProvider = context.watch<UserDiscountsProvider>();
    final discountedPrice = DiscountApplier.applyDiscounts(
      station,
      price,
      userProvider.discounts,
    );
    final isDiscounted =
        price != null && discountedPrice != null && discountedPrice < price;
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
    final displayPrice = isDiscounted ? discountedPrice : price;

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
                  if (isDiscounted)
                    Text(
                      price.toStringAsFixed(3),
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
