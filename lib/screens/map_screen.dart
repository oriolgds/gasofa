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
import '../models/gas_station.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/place_suggestions_service.dart';
import '../models/discount_applier.dart';
import '../providers/user_discounts_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'station_detail_screen.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/bouncing_widget.dart';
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
        final isLandscape =
            MediaQuery.sizeOf(context).width >
            MediaQuery.sizeOf(context).height;
        final baseTop = isLandscape
            ? MediaQuery.paddingOf(context).top + 12
            : MediaQuery.paddingOf(context).top + 88;
        final isRouteActive = routeProvider.isActive;

        final showCopilotBanner =
            isRouteActive &&
            routeProvider.hasCopilot &&
            _selectedStation == null;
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
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(
                          theme.brightness == Brightness.dark ? 25 : 13,
                        ),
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

            // Search, Filter, Hide Tags & Route Buttons — left column
            Positioned(
              top: baseTop,
              left: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Filter button
                  Consumer<GasStationsProvider>(
                    builder: (context, prov, _) {
                      final hasFilters = prov.activeAdditionalFiltersCount > 0;
                      return _MapFabButton(
                        icon: Icons.tune_rounded,
                        entranceDelay: const Duration(milliseconds: 0),
                        isActive: hasFilters,
                        activeGradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.tertiary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () => showFilterSheet(context, prov),
                        badge: hasFilters
                            ? prov.activeAdditionalFiltersCount.toString()
                            : null,
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Search button
                  _MapFabButton(
                    icon: Icons.search_rounded,
                    entranceDelay: const Duration(milliseconds: 60),
                    onTap: () => _showSearchDialog(context),
                  ),
                  const SizedBox(height: 10),

                  // Hide tags button
                  _MapFabButton(
                    icon: _showTags
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    entranceDelay: const Duration(milliseconds: 120),
                    isActive: !_showTags,
                    activeGradient: LinearGradient(
                      colors: [
                        theme.colorScheme.onSurfaceVariant,
                        theme.colorScheme.onSurfaceVariant.withAlpha(180),
                      ],
                    ),
                    onTap: () {
                      setState(() {
                        _showTags = !_showTags;
                      });
                    },
                  ),
                  const SizedBox(height: 10),

                  // Route Mode button
                  _MapFabButton(
                    icon: isRouteActive
                        ? Icons.close_rounded
                        : Icons.route_rounded,
                    entranceDelay: const Duration(milliseconds: 180),
                    isActive: true,
                    activeGradient: isRouteActive
                        ? LinearGradient(
                            colors: [
                              theme.colorScheme.error,
                              theme.colorScheme.error.withAlpha(200),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.tertiary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    glowColor: isRouteActive
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                    onTap: () {
                      if (isRouteActive) {
                        routeProvider.cancelActiveRoute();
                      } else {
                        routeProvider.startInputting();
                      }
                    },
                  ),
                ],
              ),
            ),

            // Map Controls (Layers, Zoom, Recenter) — right column
            AnimatedPositioned(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              right: 16,
              bottom: _selectedStation != null
                  ? MediaQuery.textScalerOf(context).scale(292)
                  : MediaQuery.textScalerOf(context).scale(140),
              child: Column(
                key: widget.mapControlsKey,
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
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 8,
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
                    child: _MapFabButton(
                      icon: Icons.layers_rounded,
                      entranceDelay: const Duration(milliseconds: 60),
                      onTap: null, // handled by PopupMenuButton
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Zoom controls
                  _ZoomControls(mapController: _mapController),

                  // Re-center button
                  if (provider.userPosition != null) ...[
                    const SizedBox(height: 10),
                    _MapFabButton(
                      icon: Icons.my_location_rounded,
                      entranceDelay: const Duration(milliseconds: 0),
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

            // Copilot banner (bottom, above station sheet)
            if (isRouteActive &&
                routeProvider.hasCopilot &&
                _selectedStation == null)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                left: 0,
                right: 0,
                bottom: MediaQuery.paddingOf(context).bottom + 8,
                child: CopilotBanner(
                  message: routeProvider.copilotMessage,
                  analysis: routeProvider.copilotAnalysis!,
                  detourStation: routeProvider.bestDetour!.station,
                  routeStation: routeProvider.routeStation!.station,
                  fuelType: provider.selectedFuelType,
                  extraDistanceKm: routeProvider.bestDetour!.extraDistanceKm,
                  isGenerating: routeProvider.isCopilotGenerating,
                ),
              ),

            // Glassmorphic active route info banner (travel time and distance in kilometers)
            if (isRouteActive && routeProvider.routeResult != null)
              Positioned(
                top: baseTop,
                left: 72,
                right: 72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withAlpha(
                          theme.brightness == Brightness.dark ? 200 : 220,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.colorScheme.primary.withAlpha(40),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(
                              theme.brightness == Brightness.dark ? 40 : 15,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.directions_car_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            routeProvider.routeResult!.durationFormatted,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onSurfaceVariant
                                  .withAlpha(100),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${routeProvider.routeResult!.distanceKm.toStringAsFixed(1)} km',
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Route loading indicator
            if (routeProvider.isLoading)
              Positioned(
                top: baseTop,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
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
    if (isDiscounted) return const Color(0xFF1976D2); // Blue for discount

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
    final logoUrl = BrandService().getLogoUrl(
      stationName,
      countryCode: countryCode,
    );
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
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(isSelected ? 100 : 55),
                blurRadius: isSelected ? 10 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo section
                if (logoUrl != null)
                  Container(
                    width: 28,
                    height: bubbleHeight,
                    color: Colors.white,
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
                    color: color.withAlpha(80),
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
                      color: color == AppColors.textLight
                          ? Colors.black54
                          : color,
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
          painter: _TrianglePainter(color: color),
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

    final Color priceColor = switch (priceCategory) {
      PriceCategory.excellent => AppColors.priceExcellent,
      PriceCategory.low => AppColors.priceGood,
      PriceCategory.medium => AppColors.priceMedium,
      PriceCategory.high => AppColors.priceHigh,
      PriceCategory.unknown => AppColors.textLight,
    };

    final theme = Theme.of(context);
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! > 7) {
          onClose();
        }
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(
                    theme.brightness == Brightness.dark ? 40 : 26,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Content
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              priceColor.withAlpha(50),
                              priceColor.withAlpha(20),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: priceColor.withAlpha(40),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            if (isDiscounted)
                              Text(
                                price.toStringAsFixed(3),
                                style: TextStyle(
                                  color: priceColor.withAlpha(150),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            Text(
                              (isDiscounted ? discountedPrice : price)
                                      ?.toStringAsFixed(3) ??
                                  '-',
                              style: TextStyle(
                                color: isDiscounted
                                    ? theme.colorScheme.primary
                                    : priceColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              station.country.priceUnit,
                              style: TextStyle(
                                color: priceColor.withAlpha(200),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          if (BrandService().getLogoUrl(
                                                station.name,
                                              ) !=
                                              null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 8.0,
                                              ),
                                              child: CachedNetworkImage(
                                                imageUrl: BrandService()
                                                    .getLogoUrl(station.name)!,
                                                height: 20,
                                                width: 20,
                                                fit: BoxFit.contain,
                                                errorListener: (_) {},
                                                errorWidget: (_, _, _) =>
                                                    const SizedBox.shrink(),
                                              ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              station.name,
                                              style: TextStyle(
                                                color:
                                                    theme.colorScheme.onSurface,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 18,
                                                letterSpacing: -0.3,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        station.address,
                                        style: TextStyle(
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          fontSize: 13,
                                          height: 1.2,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Close & Favorite Buttons
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Consumer<GasStationsProvider>(
                                      builder: (context, provider, _) {
                                        final isFav = provider.isFavorite(
                                          station.id,
                                        );
                                        return BouncingWidget(
                                          onTap: () => provider.toggleFavorite(
                                            station.id,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: isFav
                                                  ? Colors.red.withAlpha(26)
                                                  : theme
                                                        .colorScheme
                                                        .surfaceContainerHighest,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              isFav
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                        .favorite_outline_rounded,
                                              color: isFav
                                                  ? Colors.red
                                                  : theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                              size: 20,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    BouncingWidget(
                                      onTap: onClose,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close_rounded,
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Actions (Compact Row)
                  Row(
                    children: [
                      Expanded(
                        child: BouncingWidget(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    StationDetailScreen(station: station),
                              ),
                            );
                          },
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 20,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'details'.tr(),
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BouncingWidget(
                          onTap: () async {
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
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withAlpha(
                                    60,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.directions_rounded,
                                  size: 20,
                                  color: theme.colorScheme.onPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'route'.tr(),
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 500),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withAlpha(
                220,
              ), // Semi-transparent
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withAlpha(100),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(
                    theme.brightness == Brightness.dark ? 80 : 30,
                  ),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search Bar Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withAlpha(150),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.colorScheme.primary.withAlpha(30),
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          autofocus: true,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'search_hint'.tr(),
                            hintStyle: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant
                                  .withAlpha(150),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Icon(
                                Icons.search_rounded,
                                color: theme.colorScheme.primary,
                                size: 24,
                              ),
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            suffixIcon: _isLoading
                                ? Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  )
                                : _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.cancel_rounded,
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withAlpha(180),
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // No Results or Error state
                    if (_suggestions.isEmpty &&
                        !_isLoading &&
                        _searchController.text.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.location_off_rounded,
                              size: 48,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withAlpha(100),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No results found.', // Ideally tr() but keeping it as is
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Results List (Animated Size)
                    Flexible(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: _suggestions.isNotEmpty
                            ? ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                itemCount: _suggestions.length,
                                separatorBuilder: (context, index) => Divider(
                                  height: 1,
                                  indent: 64,
                                  endIndent: 24,
                                  color: theme.colorScheme.outlineVariant
                                      .withAlpha(80),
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
        ],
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

/// ─────────────────────────────────────────────────────────────────────────────
/// Modern, animated map FAB button — glassmorphism + press-scale + glow
/// ─────────────────────────────────────────────────────────────────────────────
class _MapFabButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isActive;
  final LinearGradient? activeGradient;
  final Color? glowColor;
  final String? badge;
  final Duration entranceDelay;

  const _MapFabButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.activeGradient,
    this.glowColor,
    this.badge,
    this.entranceDelay = Duration.zero,
  });

  @override
  State<_MapFabButton> createState() => _MapFabButtonState();
}

class _MapFabButtonState extends State<_MapFabButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late final AnimationController _entranceCtrl;
  late final Animation<double> _entranceFade;
  late final Animation<Offset> _entranceSlide;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Curves.easeOutCubic,
    );
    _entranceSlide =
        Tween<Offset>(begin: const Offset(-0.5, 0), end: Offset.zero).animate(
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
    final isDark = theme.brightness == Brightness.dark;

    final Color glowColor =
        widget.glowColor ??
        (widget.isActive
            ? theme.colorScheme.primary
            : theme.colorScheme.primary.withAlpha(80));

    final Color iconColor = widget.isActive
        ? Colors.white
        : theme.colorScheme.onSurface;

    final Widget buttonBody = AnimatedScale(
      scale: _pressed ? 0.88 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: widget.isActive ? widget.activeGradient : null,
              color: widget.isActive
                  ? null
                  : (isDark
                        ? Colors.grey.shade800.withAlpha(230)
                        : Colors.white.withAlpha(230)),
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isActive
                    ? Colors.white.withAlpha(60)
                    : (isDark
                          ? Colors.white.withAlpha(30)
                          : Colors.black.withAlpha(18)),
                width: 1.2,
              ),
              boxShadow: [
                if (widget.isActive)
                  BoxShadow(
                    color: glowColor.withAlpha(120),
                    blurRadius: 18,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 60 : 35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  widget.icon,
                  key: ValueKey(widget.icon),
                  color: iconColor,
                  size: 22,
                ),
              ),
            ),
          ),
          if (widget.badge != null)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: theme.colorScheme.error,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.badge!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    // When onTap is null (e.g. used as PopupMenuButton child), skip the
    // GestureDetector entirely so the parent receives taps unobstructed.
    final Widget interactive = widget.onTap == null
        ? buttonBody
        : GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap!();
            },
            onTapCancel: () => setState(() => _pressed = false),
            onTap: () {},
            child: buttonBody,
          );

    return FadeTransition(
      opacity: _entranceFade,
      child: SlideTransition(position: _entranceSlide, child: interactive),
    );
  }
}

/// ─────────────────────────────────────────────────────────────────────────────
/// Zoom controls — pill card with animated press feedback
/// ─────────────────────────────────────────────────────────────────────────────
class _ZoomControls extends StatefulWidget {
  final MapController mapController;

  const _ZoomControls({required this.mapController});

  @override
  State<_ZoomControls> createState() => _ZoomControlsState();
}

class _ZoomControlsState extends State<_ZoomControls> {
  bool _plusPressed = false;
  bool _minusPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget zoomBtn({
      required IconData icon,
      required bool pressed,
      required VoidCallback onTap,
      required VoidCallback onTapDown,
      required VoidCallback onTapUp,
    }) {
      return GestureDetector(
        onTapDown: (_) => onTapDown(),
        onTapUp: (_) {
          onTapUp();
          onTap();
        },
        onTapCancel: onTapUp,
        child: AnimatedScale(
          scale: pressed ? 0.82 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Icon(icon, size: 24, color: theme.colorScheme.onSurface),
            ),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey.shade800.withAlpha(230)
            : Colors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(30)
              : Colors.black.withAlpha(18),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 60 : 35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          zoomBtn(
            icon: Icons.add_rounded,
            pressed: _plusPressed,
            onTapDown: () => setState(() => _plusPressed = true),
            onTapUp: () => setState(() => _plusPressed = false),
            onTap: () {
              final currentZoom = widget.mapController.camera.zoom;
              if (currentZoom < 18.0) {
                widget.mapController.move(
                  widget.mapController.camera.center,
                  currentZoom + 1.0,
                );
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: 1,
              color: (isDark ? Colors.white : Colors.black).withAlpha(20),
            ),
          ),
          zoomBtn(
            icon: Icons.remove_rounded,
            pressed: _minusPressed,
            onTapDown: () => setState(() => _minusPressed = true),
            onTapUp: () => setState(() => _minusPressed = false),
            onTap: () {
              final currentZoom = widget.mapController.camera.zoom;
              if (currentZoom > 3.0) {
                widget.mapController.move(
                  widget.mapController.camera.center,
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
