/// Favorites screen showing the saved gas stations
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../models/fuel_type.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../widgets/fuel_picker_sheet.dart';
import 'station_detail_screen.dart';

Color _fuelCategoryColor(FuelType fuel) {
  switch (fuel) {
    case FuelType.gasolina95:
    case FuelType.gasolina98:
      return const Color(0xFF5B8FC9);
    case FuelType.dieselA:
    case FuelType.dieselB:
    case FuelType.dieselPremium:
      return const Color(0xFFC49A3C);
    case FuelType.glp:
    case FuelType.gnc:
      return const Color(0xFF5EAD7D);
  }
}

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

  @override
  void didUpdateWidget(FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && oldWidget.isActive) {
      _localList = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        bool needsRefresh = _localList == null ||
            _lastSortMode != provider.sortMode ||
            _lastFuelType != provider.selectedFuelType;

        if (needsRefresh) {
          _localList = List.from(provider.favoriteStations);
          _lastSortMode = provider.sortMode;
          _lastFuelType = provider.selectedFuelType;
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
                child: _buildHeader(context, provider, _localList!)),
            if (_localList!.isEmpty)
              SliverFillRemaining(child: _buildEmptyState(context))
            else
              _buildStationsList(context, provider, _localList!),
          ],
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    GasStationsProvider provider,
    List<GasStation> stations,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tus Favoritos',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => showFuelPickerSheet(context, provider),
                child: Builder(
                  builder: (context) {
                    final color = _fuelCategoryColor(provider.selectedFuelType);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: color.withAlpha(60),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            provider.selectedFuelType.icon,
                            size: 14,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            provider.selectedFuelType.displayName,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 14,
                            color: color,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${stations.length} gasolineras guardadas',
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),

          // Sort options
          if (stations.isNotEmpty) ...[
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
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
    List<GasStation> stations,
  ) {

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final station = stations[index];
        final price = station.getPrice(provider.selectedFuelType);
        final priceCategory = provider.getCategoryForPrice(price);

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
              'No tienes favoritos aún',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Toca el corazón en cualquier gasolinera para guardarla y verla aquí',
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

  const _FavoriteStationCard({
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
