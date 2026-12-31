/// Redesigned map screen with always-visible stations and price markers
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_file_store/dio_cache_interceptor_file_store.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/place_suggestions_service.dart';
import '../models/discount_applier.dart';
import '../providers/user_discounts_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'station_detail_screen.dart';
import '../widgets/app_ui.dart';
import '../widgets/filter_sheet.dart';
import '../services/analytics_service.dart';
import 'package:gasofa/widgets/copilot_bottom_sheet.dart';
import '../providers/route_provider.dart';
import '../widgets/route_input_sheet.dart';
import '../services/route_service.dart';
import '../services/preferences_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MapScreenRedesigned extends StatefulWidget {
  final ValueChanged<bool>? onStationSelected;
  final GlobalKey? mapControlsKey;
  final bool isActive;

  const MapScreenRedesigned({
    super.key,
    this.onStationSelected,
    this.mapControlsKey,
    this.isActive = true,
  });

  @override
  State<MapScreenRedesigned> createState() => _MapScreenRedesignedState();
}

class _MapScreenRedesignedState extends State<MapScreenRedesigned> {
  final MapController _mapController = MapController();
  Timer? _debounce;
  GasStation? _selectedStation;
  GasStation? _lastSelectedStation;
  LatLngBounds? _currentBounds;
  double _currentZoom = 6.0;
  CacheStore? _cacheStore;
  RouteResult? _lastRouteResult;
  bool _lastShouldHideBottomNav = false;
  bool _isMapReady = false;
  bool _hasBeenActive = false;

  bool _showTags = true;
  int _selectedLayerIndex = 0;

  static String _cartoUrl(String style) {
    final apiKey = dotenv.env['CARTO'] ?? '';
    final keyParam = apiKey.isNotEmpty ? '?key=$apiKey' : '';
    return 'https://a.basemaps.cartocdn.com/$style/{z}/{x}/{y}{r}.png$keyParam';
  }

  late final List<Map<String, String>> _mapLayers = [
    {
      'nameKey': 'google_maps',
      'url': 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&scale=2',
      'retinaMode': 'false',
    },
    {
      'nameKey': 'esri_street',
      'url':
          'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
    },
    {
      'nameKey': 'standard_osm',
      'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    },
    {'nameKey': 'carto_light', 'url': _cartoUrl('light_all')},
    {'nameKey': 'carto_dark', 'url': _cartoUrl('dark_all')},
    {
      'nameKey': 'topographic',
      'url': 'https://a.tile.opentopomap.org/{z}/{x}/{y}.png',
    },
    {
      'nameKey': 'satellite',
      'url':
          'https://www.ign.es/wmts/pnoa-ma?request=GetTile&layer=OI.OrthoimageCoverage&TileMatrixSet=GoogleMapsCompatible&TileMatrix={z}&TileCol={x}&TileRow={y}&format=image/jpeg&Service=WMTS&Version=1.0.0',
      'overlayUrl': _cartoUrl('rastertiles/voyager_only_labels'),
    },
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _cacheStore?.close();
    if (_lastShouldHideBottomNav) {
      widget.onStationSelected?.call(false);
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedMapLayer();
    getTemporaryDirectory().then((dir) {
      if (mounted) {
        setState(() {
          _cacheStore = FileCacheStore(
            '${dir.path}${Platform.pathSeparator}MapTiles',
          );
        });
      }
    });
  }

  void _loadSavedMapLayer() async {
    final prefs = await PreferencesService.getInstance();
    final savedIndex = prefs.selectedMapLayerIndex;
    if (mounted && savedIndex >= 0 && savedIndex < _mapLayers.length) {
      setState(() {
        _selectedLayerIndex = savedIndex;
      });
    }
  }

  void _showSearchDialog(BuildContext context) {
    final stationsProvider = context.read<GasStationsProvider>();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close Search',
      barrierColor: Colors.black.withAlpha(70),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const _CitySearchDialog();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 8 * animation.value,
            sigmaY: 8 * animation.value,
          ),
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
    ).then((result) {
      if (!mounted) return;
      if (result != null && result is Map<String, dynamic>) {
        final latLng = result['latLng'] as LatLng;
        final name = result['name'] as String;

        stationsProvider.applyCityFilterDirect(
          lat: latLng.latitude,
          lng: latLng.longitude,
          displayName: name,
        );

        if (latLng.latitude.isFinite && latLng.longitude.isFinite) {
          _mapController.move(latLng, 13.0);
        }
      }
    });
  }

  /*
  /// Simulates a route analysis by picking two visible stations.
  void _showCopilotSimulation(
    BuildContext context,
    GasStationsProvider provider,
  ) {
    // Get visible stations with prices
    List<GasStation> stations;
    if (_currentBounds != null) {
      stations = provider.getStationsForMap(
        bounds: _currentBounds!,
        zoom: _currentZoom,
      );
    } else {
      stations = provider.allFilteredStations;
    }

    // Filter to stations that have a price for the selected fuel
    final withPrice = stations
        .where((s) => s.getPrice(provider.selectedFuelType) != null)
        .toList();

    if (withPrice.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Necesitas al menos 2 gasolineras visibles con precio para simular.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Sort by price ascending
    withPrice.sort((a, b) {
      final pa = a.getPrice(provider.selectedFuelType)!;
      final pb = b.getPrice(provider.selectedFuelType)!;
      return pa.compareTo(pb);
    });

    // Cheapest = detour station, second cheapest = "on route" station
    final detourStation = withPrice[0];
    final routeStation = withPrice[1];

    showCopilotSheet(
      context,
      routeStation: routeStation,
      detourStation: detourStation,
      fuelType: provider.selectedFuelType,
      extraDistanceKm: 5.0,
    );
  }
  */

  @override
  Widget build(BuildContext context) {
    if (widget.isActive && !_hasBeenActive) {
      _hasBeenActive = true;
    }

    if (!_hasBeenActive) {
      return const SizedBox.shrink(); // Prevent CanvasKit WebGL crashes when initialized off-screen
    }

    final theme = Theme.of(context);

    return Consumer2<GasStationsProvider, RouteProvider>(
      builder: (context, provider, routeProvider, _) {
        // MainShell owns the app bar; overlays use only content spacing here.
        final baseTop = AppDesign.screenPadding;
        final isRouteActive = routeProvider.isActive;
        final mapLayerTooltip = _mapTooltip('map_layer', 'Map layer');
        final routeLabel = _mapTooltip('route', 'Route');
        final routeTooltip = isRouteActive
            ? _mapTooltip('close_route', 'Close route')
            : routeLabel;

        final showRouteSummary =
            isRouteActive &&
            routeProvider.routeResult != null &&
            _selectedStation == null;
        final showCopilotBanner = showRouteSummary && routeProvider.hasCopilot;
        final showStationSheet = _selectedStation != null;
        final shouldHide = showCopilotBanner || showStationSheet;

        if (shouldHide != _lastShouldHideBottomNav) {
          _lastShouldHideBottomNav = shouldHide;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.onStationSelected?.call(shouldHide);
            }
          });
        }

        if (isRouteActive &&
            routeProvider.routeResult != null &&
            routeProvider.routeResult != _lastRouteResult &&
            _isMapReady) {
          _lastRouteResult = routeProvider.routeResult;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && routeProvider.routeResult != null) {
              try {
                final mapSize = _mapController.camera.size;
                final paddingV = mapSize.height > 240
                    ? 120.0
                    : mapSize.height * 0.1;
                final paddingH = mapSize.width > 96
                    ? 48.0
                    : mapSize.width * 0.1;

                _mapController.fitCamera(
                  CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints(
                      routeProvider.routeResult!.points,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: paddingH,
                      vertical: paddingV,
                    ),
                  ),
                );
              } catch (e) {
                // Ignore if map is not fully initialized
              }
            }
          });
        } else if (!isRouteActive && _lastRouteResult != null) {
          _lastRouteResult = null;
        }

        // Default center (Spain)
        double centerLat = 40.4168;
        double centerLng = -3.7038;
        double zoom = 6.0;

        // Center on user or stations
        if (provider.userPosition != null) {
          centerLat = provider.userPosition!.latitude;
          centerLng = provider.userPosition!.longitude;
          zoom = 12.0;
        } else if (provider.allFilteredStations.isNotEmpty) {
          final first = provider.allFilteredStations.first;
          centerLat = first.latitude;
          centerLng = first.longitude;
          zoom = 11.0;
        }

        if (!centerLat.isFinite || !centerLng.isFinite) {
          centerLat = 40.4168;
          centerLng = -3.7038;
          zoom = 6.0;
        }

        return Stack(
          children: [
            // Map
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(centerLat, centerLng),
                initialZoom: zoom,
                maxZoom: 18.0,
                onMapReady: () {
                  if (mounted) {
                    setState(() {
                      _isMapReady = true;
                      _currentBounds = _mapController.camera.visibleBounds;
                      _currentZoom = _mapController.camera.zoom;
                    });
                    provider.scheduleMapDataCheck(
                      _mapController.camera.visibleBounds,
                    );
                  }
                },
                onTap: (_, _) {
                  if (_selectedStation != null) {
                    setState(() {
                      _lastSelectedStation = _selectedStation;
                      _selectedStation = null;
                    });
                    widget.onStationSelected?.call(false);
                  }
                },
                onPositionChanged: (position, hasGesture) {
                  // Debounce map updates to prevent lag
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 200), () {
                    if (mounted) {
                      if (position.zoom < _currentZoom) {
                        AnalyticsService.logMapZoomOut(position.zoom);
                      }
                      setState(() {
                        _currentBounds = position.visibleBounds;
                        _currentZoom = position.zoom;
                      });

                      // Detect country change from map center and trigger fetch if needed
                      provider.updateCountryFromCoordinates(
                        position.center.latitude,
                        position.center.longitude,
                      );

                      // Schedule background data load for visible area
                      provider.scheduleMapDataCheck(position.visibleBounds);
                    }
                  });
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                // Map tiles based on selected layer
                TileLayer(
                  urlTemplate: _mapLayers[_selectedLayerIndex]['url']!,
                  userAgentPackageName: 'com.gasofa.app',
                  retinaMode:
                      _mapLayers[_selectedLayerIndex]['retinaMode'] == 'false'
                      ? false
                      : RetinaMode.isHighDensity(context),
                  tileProvider: _cacheStore != null
                      ? CachedTileProvider(store: _cacheStore!)
                      : null,
                  evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                ),

                // Label overlay (e.g. town and city names on satellite view)
                if (_mapLayers[_selectedLayerIndex]['overlayUrl'] != null)
                  TileLayer(
                    urlTemplate: _mapLayers[_selectedLayerIndex]['overlayUrl']!,
                    userAgentPackageName: 'com.gasofa.app',
                    retinaMode: RetinaMode.isHighDensity(context),
                    tileProvider: _cacheStore != null
                        ? CachedTileProvider(store: _cacheStore!)
                        : null,
                    evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                  ),

                // User location
                if (provider.userPosition != null &&
                    provider.userPosition!.latitude.isFinite &&
                    provider.userPosition!.longitude.isFinite)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          provider.userPosition!.latitude,
                          provider.userPosition!.longitude,
                        ),
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary.withAlpha(77),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                // Route polyline (placed here so station price tags are rendered on top)
                if (isRouteActive && routeProvider.routeResult != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: routeProvider.routeResult!.points,
                        color: theme.colorScheme.primary,
                        strokeWidth: 5.0,
                        borderColor: theme.colorScheme.primary.withAlpha(80),
                        borderStrokeWidth: 2.0,
                      ),
                    ],
                  ),

                // Stations (sorted so green/cheap appear on top)
                MarkerLayer(
                  markers: () {
                    if (!_showTags) return <Marker>[];
                    // Use optimized grid-based filtering
                    List<GasStation> stations;

                    if (isRouteActive) {
                      final routeStations = routeProvider.stationsOnRoute
                          .map((sr) => sr.station)
                          .toList();

                      // Filter by bounds if bounds are available
                      final List<GasStation> visibleRouteStations;
                      if (_currentBounds != null) {
                        final paddedBounds = LatLngBounds(
                          LatLng(
                            _currentBounds!.south - 0.1,
                            _currentBounds!.west - 0.1,
                          ),
                          LatLng(
                            _currentBounds!.north + 0.1,
                            _currentBounds!.east + 0.1,
                          ),
                        );
                        final minLat = paddedBounds.south;
                        final maxLat = paddedBounds.north;
                        final minLng = paddedBounds.west;
                        final maxLng = paddedBounds.east;

                        visibleRouteStations = routeStations.where((s) {
                          final lat = s.latitude;
                          final lng = s.longitude;
                          return lat >= minLat &&
                              lat <= maxLat &&
                              lng >= minLng &&
                              lng <= maxLng;
                        }).toList();
                      } else {
                        visibleRouteStations = routeStations;
                      }

                      if (_currentZoom >= 13.0) {
                        stations = visibleRouteStations;
                      } else {
                        // Grid Size Formula: 240.0 / 2^zoom
                        final double gridSize = 240.0 / pow(2, _currentZoom);

                        // Max Per Cell Formula: Increases as we zoom in
                        final int maxPerCell = max(
                          1,
                          ((_currentZoom - 5) / 3).floor() + 1,
                        );

                        final Map<int, List<GasStation>> grid = {};

                        for (final s in visibleRouteStations) {
                          final int latKey = ((s.latitude + 90.0) / gridSize)
                              .floor();
                          final int lngKey = ((s.longitude + 180.0) / gridSize)
                              .floor();
                          final int key = latKey * 1000000 + lngKey;

                          List<GasStation>? cell = grid[key];
                          if (cell == null) {
                            cell = [];
                            grid[key] = cell;
                          }
                          cell.add(s);
                        }

                        final List<GasStation> result = [];

                        for (final stationsInCell in grid.values) {
                          if (stationsInCell.length <= maxPerCell) {
                            result.addAll(stationsInCell);
                          } else {
                            final List<(GasStation, double)> topK = [];

                            for (final s in stationsInCell) {
                              final basePrice = s.getPrice(
                                provider.selectedFuelType,
                              );
                              final pS =
                                  provider.getDiscountedPrice(
                                    s,
                                    provider.selectedFuelType,
                                  ) ??
                                  (basePrice ?? double.infinity);

                              if (topK.length < maxPerCell) {
                                topK.add((s, pS));
                                if (topK.length == maxPerCell) {
                                  topK.sort((a, b) => a.$2.compareTo(b.$2));
                                }
                              } else {
                                if (pS < topK.last.$2) {
                                  topK.removeLast();
                                  int insertIdx = topK.length;
                                  for (int i = 0; i < topK.length; i++) {
                                    if (pS < topK[i].$2) {
                                      insertIdx = i;
                                      break;
                                    }
                                  }
                                  topK.insert(insertIdx, (s, pS));
                                }
                              }
                            }

                            for (final item in topK) {
                              result.add(item.$1);
                            }
                          }
                        }

                        stations = result;
                      }
                    } else if (_currentBounds != null) {
                      stations = provider.getStationsForMap(
                        bounds: _currentBounds!,
                        zoom: _currentZoom,
                      );
                    } else {
                      // Fallback if no bounds yet (e.g. init)
                      // Don't show anything until we know where we are, or show filtered if few
                      if (provider.allFilteredStations.length < 50) {
                        stations = provider.allFilteredStations;
                      } else {
                        stations = [];
                      }
                    }

                    // Pre-compute station info (category, discounted price) once per station
                    // to avoid repeated heavy discount parsing during sort and marker creation.
                    final stationsWithInfo = stations.map((station) {
                      final category = provider.getCategoryForStation(station);
                      final originalPrice = station.getPrice(
                        provider.selectedFuelType,
                      );
                      final discountedPrice = provider.getDiscountedPrice(
                        station,
                        provider.selectedFuelType,
                      );
                      final isDiscounted = provider.isDiscounted(
                        station,
                        provider.selectedFuelType,
                      );

                      return (
                        station: station,
                        category: category,
                        originalPrice: originalPrice,
                        discountedPrice: discountedPrice,
                        isDiscounted: isDiscounted,
                      );
                    }).toList();

                    // Sort by discounted price DESCENDING so cheaper ones are last (on top)
                    // If prices are equal (or unknown), fallback to category
                    const order = {
                      PriceCategory.high: 0,
                      PriceCategory.unknown: 1,
                      PriceCategory.medium: 2,
                      PriceCategory.low: 3,
                      PriceCategory.excellent: 4,
                    };

                    stationsWithInfo.sort((a, b) {
                      final catComp = order[a.category]!.compareTo(
                        order[b.category]!,
                      );
                      if (catComp != 0) return catComp;

                      final priceA = a.discountedPrice ?? double.infinity;
                      final priceB = b.discountedPrice ?? double.infinity;
                      return priceB.compareTo(priceA);
                    });

                    return stationsWithInfo
                        .where(
                          (item) =>
                              item.station.latitude.isFinite &&
                              item.station.longitude.isFinite,
                        )
                        .map((item) {
                          return Marker(
                            point: LatLng(
                              item.station.latitude,
                              item.station.longitude,
                            ),
                            width: 80,
                            height: 46,
                            child: GestureDetector(
                              onTap: () {
                                if (_selectedStation?.id != item.station.id) {
                                  setState(() {
                                    _lastSelectedStation = _selectedStation;
                                    _selectedStation = item.station;
                                  });
                                  widget.onStationSelected?.call(true);
                                }
                                if (item.station.latitude.isFinite &&
                                    item.station.longitude.isFinite) {
                                  _mapController.move(
                                    LatLng(
                                      item.station.latitude,
                                      item.station.longitude,
                                    ),
                                    _mapController.camera.zoom,
                                  );
                                }
                              },
                              child: _PriceMarker(
                                price: item.originalPrice,
                                category: item.category,
                                isSelected:
                                    _selectedStation?.id == item.station.id,
                                stationName: item.station.name,
                                countryCode: item.station.country.code,
                                isDiscounted: item.isDiscounted,
                                discountedPrice: item.discountedPrice,
                              ),
                            ),
                          );
                        })
                        .toList();
                  }(),
                ),

                // Origin / destination markers
                if (isRouteActive && routeProvider.routeResult != null)
                  MarkerLayer(
                    markers: [
                      if (routeProvider.origin != null)
                        Marker(
                          point: LatLng(
                            routeProvider.origin!.lat,
                            routeProvider.origin!.lng,
                          ),
                          width: 36,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF2E7D32).withAlpha(100),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.trip_origin,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      if (routeProvider.destination != null)
                        Marker(
                          point: LatLng(
                            routeProvider.destination!.lat,
                            routeProvider.destination!.lng,
                          ),
                          width: 36,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.error.withAlpha(100),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.flag_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),

            // Loading Indicator - completely hide syncStatus explicitly
            if (provider.processingStatus != null ||
                ((provider.loadingState == LoadingState.loading ||
                        provider.loadingState == LoadingState.syncing) &&
                    provider.allFilteredStations.isEmpty))
              Positioned(
                top: baseTop,
                right: AppDesign.screenPadding,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.12),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          provider.processingStatus ?? 'loading'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Primary map controls — top left.
            Positioned(
              top: baseTop,
              left: AppDesign.screenPadding,
              child: Column(
                key: widget.mapControlsKey,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Mode button
                  _MapFabButton(
                    icon: isRouteActive
                        ? Icons.close_rounded
                        : Icons.route_rounded,
                    tooltip: routeTooltip,
                    label: isRouteActive ? null : routeLabel,
                    entranceDelay: const Duration(milliseconds: 180),
                    isActive: isRouteActive,
                    selected: isRouteActive,
                    onTap: () {
                      if (isRouteActive) {
                        routeProvider.cancelActiveRoute();
                      } else {
                        routeProvider.startInputting();
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Filter button
                  Consumer<GasStationsProvider>(
                    builder: (context, prov, _) {
                      final hasFilters = prov.activeAdditionalFiltersCount > 0;
                      return _MapFabButton(
                        icon: Icons.tune_rounded,
                        tooltip: _mapTooltip('filters_title', 'Filters'),
                        entranceDelay: Duration.zero,
                        isActive: hasFilters,
                        selected: hasFilters,
                        onTap: () => showFilterSheet(context, prov),
                        badge: hasFilters
                            ? prov.activeAdditionalFiltersCount.toString()
                            : null,
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Search button
                  _MapFabButton(
                    icon: Icons.search_rounded,
                    tooltip: _mapTooltip(
                      'search_gas_stations',
                      'Search gas stations',
                    ),
                    entranceDelay: const Duration(milliseconds: 60),
                    onTap: () => _showSearchDialog(context),
                  ),
                  const SizedBox(height: 12),

                  // Hide tags button
                  _MapFabButton(
                    icon: _showTags
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    tooltip: _showTags
                        ? _mapTooltip(
                            'hide_station_prices',
                            'Hide station prices',
                          )
                        : _mapTooltip(
                            'show_station_prices',
                            'Show station prices',
                          ),
                    entranceDelay: const Duration(milliseconds: 120),
                    isActive: !_showTags,
                    selected: !_showTags,
                    onTap: () {
                      setState(() {
                        _showTags = !_showTags;
                      });
                    },
                  ),
                ],
              ),
            ),

            // Layers, zoom and recenter — bottom right.
            Positioned(
              right: AppDesign.screenPadding,
              bottom: AppDesign.screenPadding,
              child: SizedBox(
                width: 48,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Layers button
                    PopupMenuButton<int>(
                      initialValue: _selectedLayerIndex,
                      onSelected: (int index) {
                        setState(() {
                          _selectedLayerIndex = index;
                        });
                        PreferencesService.getInstance().then((prefs) {
                          prefs.setSelectedMapLayerIndex(index);
                        });
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDesign.rounded(AppDesign.cardRadius),
                      ),
                      tooltip: mapLayerTooltip,
                      icon: Icon(
                        Icons.layers_rounded,
                        size: 22,
                        semanticLabel: mapLayerTooltip,
                      ),
                      iconSize: 22,
                      padding: EdgeInsets.zero,
                      style: _mapIconButtonStyle(theme.colorScheme),
                      color: theme.colorScheme.surfaceContainerLow,
                      shadowColor: theme.colorScheme.shadow,
                      elevation: 3,
                      offset: const Offset(-10, 0),
                      itemBuilder: (BuildContext context) {
                        return List<PopupMenuEntry<int>>.generate(
                          _mapLayers.length,
                          (int index) {
                            return PopupMenuItem<int>(
                              value: index,
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: index == _selectedLayerIndex
                                          ? theme.colorScheme.primary
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: index == _selectedLayerIndex
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.outlineVariant,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    _mapLayers[index]['nameKey']!.tr(),
                                    style: TextStyle(
                                      fontWeight: index == _selectedLayerIndex
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: index == _selectedLayerIndex
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Zoom controls
                    _ZoomControls(mapController: _mapController),

                    // Re-center button
                    if (provider.userPosition != null) ...[
                      const SizedBox(height: 12),
                      _MapFabButton(
                        icon: Icons.my_location_rounded,
                        tooltip: _mapTooltip(
                          'recenter_map',
                          'Recenter on your location',
                        ),
                        entranceDelay: Duration.zero,
                        onTap: () async {
                          if (provider.userPosition != null &&
                              provider.userPosition!.latitude.isFinite &&
                              provider.userPosition!.longitude.isFinite) {
                            _mapController.move(
                              LatLng(
                                provider.userPosition!.latitude,
                                provider.userPosition!.longitude,
                              ),
                              14.0,
                            );
                          }

                          final previousCenter = _mapController.camera.center;
                          final previousZoom = _mapController.camera.zoom;

                          await provider.fetchUserLocation();

                          if (provider.userPosition != null &&
                              _mapController.camera.center == previousCenter &&
                              _mapController.camera.zoom == previousZoom &&
                              provider.userPosition!.latitude.isFinite &&
                              provider.userPosition!.longitude.isFinite) {
                            _mapController.move(
                              LatLng(
                                provider.userPosition!.latitude,
                                provider.userPosition!.longitude,
                              ),
                              14.0,
                            );
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Selected station sheet (Animated)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              left: 0,
              right: 0,
              bottom: _selectedStation != null ? 0 : -350,
              child: _selectedStation != null || _lastSelectedStation != null
                  ? _StationSheet(
                      station: _selectedStation ?? _lastSelectedStation!,
                      provider: provider,
                      onClose: () {
                        setState(() {
                          _lastSelectedStation = _selectedStation;
                          _selectedStation = null;
                        });
                        widget.onStationSelected?.call(false);
                      },
                    )
                  : const SizedBox.shrink(),
            ),

            // Route input overlay (sits on top of everything)
            const RouteInputOverlay(),

            // Route summary and copilot guidance share the bottom safe area.
            if (showRouteSummary)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (routeProvider.hasCopilot)
                              CopilotBanner(
                                message: routeProvider.copilotMessage,
                                analysis: routeProvider.copilotAnalysis!,
                                detourStation:
                                    routeProvider.bestDetour!.station,
                                routeStation:
                                    routeProvider.routeStation!.station,
                                fuelType: provider.selectedFuelType,
                                extraDistanceKm:
                                    routeProvider.bestDetour!.extraDistanceKm,
                                isGenerating: routeProvider.isCopilotGenerating,
                              ),
                            RouteSummaryCard(
                              result: routeProvider.routeResult!,
                              stationCount:
                                  routeProvider.stationsOnRoute.length,
                              onPlanStops: () => showCopilotSheet(context),
                              onEdit: routeProvider.cancelActiveRoute,
                              onCancel: routeProvider.clearRoute,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Route loading indicator
            if (routeProvider.isLoading)
              Positioned(
                top: baseTop,
                right: AppDesign.screenPadding,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.12),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Calculando ruta…',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PriceMarker extends StatelessWidget {
  final double? price;
  final PriceCategory category;
  final bool isSelected;
  final String stationName;
  final String? countryCode;
  final bool isDiscounted;
  final double? discountedPrice;

  const _PriceMarker({
    required this.price,
    required this.category,
    required this.isSelected,
    required this.stationName,
    this.countryCode,
    this.isDiscounted = false,
    this.discountedPrice,
  });

  Color get color {
    switch (category) {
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
    final logoUrl = BrandService().getLogoUrl(
      stationName,
      countryCode: countryCode,
    );
    final markerColor = isDiscounted
        ? theme.colorScheme.primary
        : category == PriceCategory.unknown
        ? theme.colorScheme.onSurfaceVariant
        : color;
    final borderWidth = isSelected ? 2.5 : 1.8;
    final bubbleHeight = 32.0;
    final pointerSize = 6.0;

    final bubbleWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Bubble
        Container(
          height: bubbleHeight,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            border: Border.all(color: markerColor, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: markerColor.withValues(alpha: isSelected ? 0.4 : 0.22),
                blurRadius: isSelected ? 10 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: AppDesign.rounded(AppDesign.controlRadius - 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo section
                if (logoUrl != null)
                  Container(
                    width: 28,
                    height: bubbleHeight,
                    color: theme.colorScheme.surface,
                    padding: const EdgeInsets.all(3),
                    child: CachedNetworkImage(
                      imageUrl: logoUrl,
                      fit: BoxFit.contain,
                      errorListener: (_) {},
                      errorWidget: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                // Divider only when logo shown
                if (logoUrl != null)
                  Container(
                    width: 1,
                    height: bubbleHeight,
                    color: markerColor.withValues(alpha: 0.32),
                  ),

                // Price
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Text(
                    (isDiscounted ? discountedPrice : price) != null
                        ? (isDiscounted ? discountedPrice : price)!
                              .toStringAsFixed(3)
                        : '-',
                    style: TextStyle(
                      color: category == PriceCategory.unknown
                          ? theme.colorScheme.onSurfaceVariant
                          : markerColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Pointer triangle
        CustomPaint(
          size: Size(pointerSize * 2, pointerSize),
          painter: _TrianglePainter(color: markerColor),
        ),
      ],
    );

    if (isSelected) {
      return AnimatedScale(
        scale: 1.12,
        duration: const Duration(milliseconds: 150),
        child: bubbleWidget,
      );
    }

    return bubbleWidget;
  }
}

/// Paints a downward-pointing triangle for the map marker pointer
class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

class _StationSheet extends StatelessWidget {
  final GasStation station;
  final GasStationsProvider provider;
  final VoidCallback onClose;

  const _StationSheet({
    required this.station,
    required this.provider,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final price = station.getPrice(provider.selectedFuelType);
    final userProvider = context.watch<UserDiscountsProvider>();
    final discountedPrice = DiscountApplier.applyDiscounts(
      station,
      price,
      userProvider.discounts,
    );
    final isDiscounted =
        price != null && discountedPrice != null && discountedPrice < price;
    final priceCategory = provider.getCategoryForStation(station);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final priceColor = switch (priceCategory) {
      PriceCategory.excellent => AppColors.priceExcellent,
      PriceCategory.low => AppColors.priceGood,
      PriceCategory.medium => AppColors.priceMedium,
      PriceCategory.high => AppColors.priceHigh,
      PriceCategory.unknown => colorScheme.onSurfaceVariant,
    };
    final displayPrice = isDiscounted ? discountedPrice : price;
    final logoUrl = BrandService().getLogoUrl(
      station.name,
      countryCode: station.country.code,
    );

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! > 7) {
          onClose();
        }
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: AppCard(
            color: colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: AppDesign.rounded(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (logoUrl != null) ...[
                        Container(
                          width: 32,
                          height: 32,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: AppDesign.rounded(
                              AppDesign.controlRadius,
                            ),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.contain,
                            errorListener: (_) {},
                            errorWidget: (_, _, _) => Icon(
                              Icons.local_gas_station_rounded,
                              color: colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Text(
                          station.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Consumer<GasStationsProvider>(
                        builder: (context, provider, _) {
                          final isFavorite = provider.isFavorite(station.id);
                          return IconButton(
                            onPressed: () =>
                                provider.toggleFavorite(station.id),
                            tooltip: 'your_favorites'.tr(),
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              color: isFavorite
                                  ? colorScheme.error
                                  : colorScheme.onSurfaceVariant,
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: 40,
                              height: 40,
                            ),
                            padding: EdgeInsets.zero,
                          );
                        },
                      ),
                      IconButton(
                        onPressed: onClose,
                        tooltip: 'close'.tr(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isDiscounted
                              ? colorScheme.primaryContainer
                              : priceColor.withValues(alpha: 0.12),
                          border: Border.all(
                            color: isDiscounted
                                ? colorScheme.primary
                                : priceColor.withValues(alpha: 0.28),
                          ),
                          borderRadius: AppDesign.rounded(
                            AppDesign.controlRadius,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: isDiscounted
                                    ? colorScheme.onPrimaryContainer
                                    : priceColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              station.country.priceUnit,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isDiscounted
                                    ? colorScheme.onPrimaryContainer
                                    : priceColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          station.address,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    StationDetailScreen(station: station),
                              ),
                            );
                          },
                          icon: const Icon(Icons.info_outline_rounded),
                          label: Text('details'.tr()),
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primaryContainer,
                            foregroundColor: colorScheme.onPrimaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDesign.rounded(
                                AppDesign.controlRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            final url = Uri.parse(
                              'https://www.google.com/maps/dir/?api=1&destination=${station.latitude},${station.longitude}',
                            );
                            if (await canLaunchUrl(url)) {
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                          icon: const Icon(Icons.directions_rounded),
                          label: Text('route'.tr()),
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDesign.rounded(
                                AppDesign.controlRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CitySearchDialog extends StatefulWidget {
  const _CitySearchDialog();

  @override
  State<_CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends State<_CitySearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final PlaceSuggestionsService _suggestionsService = PlaceSuggestionsService();
  List<PlaceSuggestion> _suggestions = [];
  Timer? _debounce;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final results = await _suggestionsService.getSuggestions(query);
      if (mounted) {
        setState(() {
          _suggestions = results;
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: AppDesign.screenPadding,
        vertical: 24,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 500),
          child: AppCard(
            color: colorScheme.surfaceContainerLow,
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: AppDesign.rounded(AppDesign.cardRadius),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      autofocus: true,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'search_hint'.tr(),
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        filled: true,
                        fillColor: colorScheme.surfaceContainerHighest,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colorScheme.primary,
                        ),
                        suffixIcon: _isLoading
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
                                icon: Icon(
                                  Icons.cancel_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () => _searchController.clear(),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: AppDesign.rounded(
                            AppDesign.controlRadius,
                          ),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppDesign.rounded(
                            AppDesign.controlRadius,
                          ),
                          borderSide: BorderSide(
                            color: colorScheme.outlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: AppDesign.rounded(
                            AppDesign.controlRadius,
                          ),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_suggestions.isEmpty &&
                      !_isLoading &&
                      _searchController.text.isNotEmpty)
                    const EmptyState(
                      icon: Icons.location_off_rounded,
                      title: 'No results found.',
                    ),
                  Flexible(
                    child: AnimatedSize(
                      duration: AppDesign.mediumAnimation,
                      curve: Curves.easeOutCubic,
                      child: _suggestions.isNotEmpty
                          ? ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: _suggestions.length,
                              separatorBuilder: (context, index) => Divider(
                                height: 1,
                                indent: 64,
                                endIndent: 24,
                                color: colorScheme.outlineVariant.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              itemBuilder: (context, index) {
                                final suggestion = _suggestions[index];
                                return _AnimatedSearchResult(
                                  index: index,
                                  suggestion: suggestion,
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    Navigator.pop(context, {
                                      'latLng': LatLng(
                                        suggestion.lat,
                                        suggestion.lng,
                                      ),
                                      'name': suggestion.displayName,
                                    });
                                  },
                                );
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedSearchResult extends StatelessWidget {
  final int index;
  final PlaceSuggestion suggestion;
  final VoidCallback onTap;

  const _AnimatedSearchResult({
    required this.index,
    required this.suggestion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 300)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: theme.colorScheme.primary.withAlpha(30),
          highlightColor: theme.colorScheme.primary.withAlpha(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion.displayName,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        suggestion.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant.withAlpha(100),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Resolves a tooltip translation when available, with a usable fallback for
/// map actions whose keys have not been added to the translation files yet.
String _mapTooltip(String key, String fallback) =>
    key.trExists() ? key.tr() : fallback;

/// Shared Material 3 tonal styling for compact map controls.
ButtonStyle _mapIconButtonStyle(
  ColorScheme colorScheme, {
  bool isActive = false,
}) {
  final backgroundColor = isActive
      ? colorScheme.primaryContainer
      : colorScheme.surfaceContainerHigh;
  final foregroundColor = isActive
      ? colorScheme.onPrimaryContainer
      : colorScheme.onSurfaceVariant;

  return IconButton.styleFrom(
    backgroundColor: backgroundColor,
    foregroundColor: foregroundColor,
    disabledBackgroundColor: backgroundColor,
    disabledForegroundColor: foregroundColor,
    fixedSize: const Size(48, 48),
    iconSize: 22,
    padding: EdgeInsets.zero,
    shape: const CircleBorder(),
    side: BorderSide(
      color: isActive ? colorScheme.primary : colorScheme.outlineVariant,
    ),
    elevation: 0,
    animationDuration: AppDesign.shortAnimation,
  );
}

/// Animated Material 3 map control with an optional extended label.
class _MapFabButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool isActive;
  final bool? selected;
  final String? badge;
  final String? label;
  final Duration entranceDelay;

  const _MapFabButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.isActive = false,
    this.selected,
    this.badge,
    this.label,
    this.entranceDelay = Duration.zero,
  });

  @override
  State<_MapFabButton> createState() => _MapFabButtonState();
}

class _MapFabButtonState extends State<_MapFabButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late final Animation<double> _entranceFade;
  late final Animation<Offset> _entranceSlide;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: AppDesign.mediumAnimation,
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Curves.easeOutCubic,
    );
    _entranceSlide =
        Tween<Offset>(begin: const Offset(-0.25, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic),
        );

    Future.delayed(widget.entranceDelay, () {
      if (mounted) _entranceCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconWidget = AnimatedSwitcher(
      duration: AppDesign.shortAnimation,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Icon(
        widget.icon,
        key: ValueKey(widget.icon),
        size: 22,
        semanticLabel: widget.label == null ? widget.tooltip : null,
      ),
    );

    Widget control;
    if (widget.label != null) {
      control = Semantics(
        selected: widget.selected,
        child: Tooltip(
          message: widget.tooltip,
          child: FilledButton.tonalIcon(
            onPressed: widget.onTap,
            icon: iconWidget,
            label: Text(widget.label!),
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              iconColor: colorScheme.onPrimaryContainer,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDesign.screenPadding,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppDesign.rounded(AppDesign.chipRadius),
              ),
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              elevation: 0,
              animationDuration: AppDesign.shortAnimation,
            ),
          ),
        ),
      );
    } else {
      control = IconButton.filledTonal(
        onPressed: widget.onTap,
        tooltip: widget.tooltip,
        icon: iconWidget,
        isSelected: widget.selected,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        padding: EdgeInsets.zero,
        style: _mapIconButtonStyle(colorScheme, isActive: widget.isActive),
      );
    }

    if (widget.badge != null) {
      control = Badge(
        label: Text(widget.badge!),
        backgroundColor: colorScheme.error,
        textColor: colorScheme.onError,
        child: control,
      );
    }

    return FadeTransition(
      opacity: _entranceFade,
      child: SlideTransition(position: _entranceSlide, child: control),
    );
  }
}

/// Material 3 tonal zoom controls with accessible, touch-friendly buttons.
class _ZoomControls extends StatelessWidget {
  final MapController mapController;

  const _ZoomControls({required this.mapController});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Widget zoomButton({
      required IconData icon,
      required String tooltip,
      required VoidCallback onPressed,
    }) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, semanticLabel: tooltip),
        iconSize: 24,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurfaceVariant,
          fixedSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          ),
          animationDuration: AppDesign.shortAnimation,
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLow,
      elevation: 1,
      shadowColor: colorScheme.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.controlRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          zoomButton(
            icon: Icons.add_rounded,
            tooltip: _mapTooltip('zoom_in', 'Zoom in'),
            onPressed: () {
              final currentZoom = mapController.camera.zoom;
              if (currentZoom < 18.0) {
                mapController.move(
                  mapController.camera.center,
                  currentZoom + 1.0,
                );
              }
            },
          ),
          Divider(
            height: 1,
            thickness: 1,
            indent: AppDesign.sectionSpacing / 2,
            endIndent: AppDesign.sectionSpacing / 2,
            color: colorScheme.outlineVariant,
          ),
          zoomButton(
            icon: Icons.remove_rounded,
            tooltip: _mapTooltip('zoom_out', 'Zoom out'),
            onPressed: () {
              final currentZoom = mapController.camera.zoom;
              if (currentZoom > 3.0) {
                mapController.move(
                  mapController.camera.center,
                  currentZoom - 1.0,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
