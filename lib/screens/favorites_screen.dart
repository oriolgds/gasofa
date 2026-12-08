/// Favorites screen showing the saved gas stations
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../models/discount_applier.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/user_discounts_provider.dart';
import '../services/brand_service.dart';
import 'package:easy_localization/easy_localization.dart';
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
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final topPad = isLandscape
        ? MediaQuery.of(context).padding.top + 8
        : MediaQuery.of(context).padding.top + 80;
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        final currentIds = provider.favoriteStationIds;
        // Detect if a new favorite was added (currentIds has IDs not in _lastFavoriteIds)
        final addedFavorites = _lastFavoriteIds == null
            ? true
            : currentIds.any((id) => !_lastFavoriteIds!.contains(id));

        bool needsRefresh =
            _localList == null ||
            _lastSortMode != provider.sortMode ||
            _lastFuelType != provider.selectedFuelType ||
            _lastPosition != provider.userPosition ||
            addedFavorites;

        if (needsRefresh) {
          _localList = List.from(provider.favoriteStations);
          _lastSortMode = provider.sortMode;
          _lastFuelType = provider.selectedFuelType;
          _lastFavoriteIds = Set.from(currentIds);
          _lastPosition = provider.userPosition;
        } else {
          // Always sync the known IDs so we can detect future additions correctly
          _lastFavoriteIds = Set.from(currentIds);
        }

        final isLoading =
            (provider.loadingState == LoadingState.loading ||
                provider.loadingState == LoadingState.syncing) &&
            provider.favoriteStationIds.isNotEmpty &&
            _localList!.isEmpty;

        final theme = Theme.of(context);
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
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeader(
                  context,
                  provider,
                  _localList!,
                  isLandscape,
                  topPad,
                ),
              ),
              if (isLoading)
                SliverFillRemaining(child: _buildSkeletonList(context))
              else if (_localList!.isEmpty)
                SliverFillRemaining(child: _buildEmptyState(context))
              else
                _buildStationsList(context, provider, _localList!, isLandscape),

              // Padding for the bottom app bar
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
    List<GasStation> stations,
    bool isLandscape,
    double topPad,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        top: topPad,
        left: 20,
        right: 20,
        bottom: isLandscape ? 12 : 20,
      ),
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isLandscape)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'your_favorites'.tr(),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            // Compact title row for landscape
            Row(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'your_favorites'.tr(),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

          // Sort options
          if (stations.isNotEmpty) ...[
            SizedBox(height: isLandscape ? 8 : 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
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
                    enabled: provider.hasLocation,
                  ),
                  const SizedBox(width: 8),
                  _buildSortChip(
                    context,
                    provider,
                    SortMode.combined,
                    Icons.balance,
                    'combined'.tr(),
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
      itemCount: 4,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withAlpha(100),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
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
            return _FavoriteStationCard(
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

        return _FavoriteStationCard(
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
                Icons.favorite_outline_rounded,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant.withAlpha(150),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'no_favorites_yet'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'favorites_hint'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 14,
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

class _FavoriteStationCard extends StatelessWidget {
  final GasStation station;
  final dynamic fuelType;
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
    final userProvider = context.watch<UserDiscountsProvider>();
    final discountedPrice = DiscountApplier.applyDiscounts(
      station,
      price,
      userProvider.discounts,
    );
    final isDiscounted =
        price != null && discountedPrice != null && discountedPrice < price;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: isInGrid
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: isInGrid
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
            : const EdgeInsets.all(14),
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
            // Brand logo
            Builder(
              builder: (context) {
                final logoUrl = BrandService().getLogoUrl(
                  station.name,
                  countryCode: station.country.code,
                );
                return SizedBox(
                  width: 42,
                  height: 42,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: logoUrl != null
                        ? CachedNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.contain,
                            errorListener: (_) {},
                            errorWidget: (_, _, _) => Icon(
                              Icons.local_gas_station_rounded,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withAlpha(100),
                              size: 28,
                            ),
                          )
                        : Icon(
                            Icons.local_gas_station_rounded,
                            color: theme.colorScheme.onSurfaceVariant.withAlpha(
                              100,
                            ),
                            size: 28,
                          ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),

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
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (station.distanceKm != null) ...[
                        Icon(
                          Icons.near_me_rounded,
                          size: 13,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          station.distanceFormatted,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          station.schedule,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 11,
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

            // Compact price badge
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: isDiscounted
                    ? const Color(
                        0xFFB3D4F5,
                      ).withAlpha(theme.brightness == Brightness.dark ? 40 : 80)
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
                  if (isDiscounted)
                    Text(
                      price.toStringAsFixed(3),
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
                        (isDiscounted ? discountedPrice : price)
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
            const SizedBox(width: 6),

            // Favorite action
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
                      horizontal: 6.0,
                      vertical: 8.0,
                    ),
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
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
