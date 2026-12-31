/// Gas station card widget for list view
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import 'package:provider/provider.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../config/design_tokens.dart';
import 'app_ui.dart';
import 'price_badge.dart';
import 'bouncing_widget.dart';

class GasStationCard extends StatelessWidget {
  final GasStation station;
  final FuelType fuelType;
  final PriceCategory priceCategory;
  final VoidCallback? onTap;

  const GasStationCard({
    super.key,
    required this.station,
    required this.fuelType,
    required this.priceCategory,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<GasStationsProvider>();
    final price = provider.getDiscountedPrice(station, fuelType);

    return BouncingWidget(
      onTap: onTap,
      scaleFactor: 0.98,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppDesign.screenPadding,
          vertical: 6,
        ),
        child: AppCard(
          color: theme.colorScheme.surfaceContainerLow,
          padding: AppDesign.cardPadding,
          child: Row(
            children: [
              // Brand logo
              _BrandLogo(
                stationName: station.name,
                countryCode: station.country.code,
              ),
              const SizedBox(width: 12),

              // Station info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      station.address,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          station.distanceFormatted,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.schedule,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            station.schedule,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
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

              // Price badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PriceBadge(price: price, category: priceCategory),
                  const SizedBox(height: 8),
                  Consumer<GasStationsProvider>(
                    builder: (context, provider, _) {
                      final isFav = provider.isFavorite(station.id);
                      return BouncingWidget(
                        onTap: () {
                          provider.toggleFavorite(station.id);
                        },
                        scaleFactor: 0.8,
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_outline_rounded,
                            color: isFav
                                ? theme.colorScheme.error
                                : theme.colorScheme.onSurfaceVariant,
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Displays the brand logo for a gas station, or an empty placeholder.
class _BrandLogo extends StatelessWidget {
  final String stationName;
  final String? countryCode;
  const _BrandLogo({required this.stationName, this.countryCode});

  @override
  Widget build(BuildContext context) {
    final logoUrl = BrandService().getLogoUrl(
      stationName,
      countryCode: countryCode,
    );

    return SizedBox(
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
    );
  }
}
