/// Station detail screen showing all fuel prices and mini map
library;

import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../widgets/blinking_cursor.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_file_store/dio_cache_interceptor_file_store.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import '../models/gas_station.dart';
import '../models/country.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';
import '../config/map_layer_config.dart';
import '../widgets/app_ui.dart';
import '../widgets/fuel_badge.dart';
import '../widgets/historical_price_chart_widget.dart';
import '../providers/tutorial_provider.dart';
import '../widgets/tutorial_overlay.dart';
import '../services/price_trend_service.dart';
import '../services/ai_copilot_service.dart';
import '../services/price_history_service.dart';
import '../services/preferences_service.dart';
import '../models/community_price_entity.dart';
import '../services/community_price_service.dart';
import '../widgets/report_price_dialog.dart';
import 'package:shimmer/shimmer.dart';

class StationDetailScreen extends StatefulWidget {
  final GasStation station;
  final bool showTutorial;

  const StationDetailScreen({
    super.key,
    required this.station,
    this.showTutorial = false,
  });

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _loadChart = false;
  final GlobalKey _chartKey = GlobalKey(debugLabel: 'priceHistoryChart');
  bool _showTutorialOverlay = false;
  int _selectedLayerIndex = 0;
  CacheStore? _cacheStore;

  String? _trendMessage;
  PriceTrendMetrics? _trendMetrics;
  bool _isLoadingTrend = false;
  bool _isGeneratingTrend = false;
  bool _trendFetched = false;
  bool _isCopilotEnabled = false;

  List<CommunityPriceEntity> _communityPrices = [];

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
    _loadCopilotEnabled();
    _fetchCommunityPrices();
    if (widget.station.country == Country.spain ||
        widget.station.country == Country.andorra) {
      _scrollController.addListener(_onScroll);
    }

    // If tutorial is active, auto-load the chart and schedule tutorial overlay
    if (widget.showTutorial && widget.station.country == Country.spain) {
      _loadChart = true;
      _fetchTrend();
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Scroll to the bottom to reveal the chart
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted && _scrollController.hasClients) {
          await _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          );
          // Show the overlay after scrolling
          await Future.delayed(const Duration(milliseconds: 300));
          if (mounted) {
            setState(() => _showTutorialOverlay = true);
          }
        }
      });
    }
  }

  Future<void> _loadSavedMapLayer() async {
    final prefs = await PreferencesService.getInstance();
    final savedIndex = prefs.selectedMapLayerIndex;
    if (mounted && MapLayerConfig.isValidIndex(savedIndex)) {
      setState(() {
        _selectedLayerIndex = savedIndex;
      });
    }
  }

  void _onScroll() {
    if (widget.station.country != Country.spain &&
        widget.station.country != Country.andorra) {
      return;
    }
    if (!_loadChart &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      setState(() {
        _loadChart = true;
      });
      _fetchTrend();
    }
  }

  Future<void> _fetchCommunityPrices() async {
    final prices = await CommunityPriceService().getCommunityPrices(
      widget.station.id,
    );
    if (mounted) {
      setState(() {
        _communityPrices = prices;
      });
    }
  }

  Future<bool> _loadCopilotEnabled() async {
    final enabled = await AiCopilotService().isCopilotEnabled();
    if (mounted) {
      setState(() => _isCopilotEnabled = enabled);
    }
    return enabled;
  }

  Future<void> _fetchTrend() async {
    if (_trendFetched) return;
    setState(() {
      _isLoadingTrend = true;
      _trendFetched = true;
    });

    final copilotEnabled = await _loadCopilotEnabled();
    if (!mounted) return;
    if (!copilotEnabled) {
      setState(() {
        _isLoadingTrend = false;
        _isGeneratingTrend = false;
        _trendMetrics = null;
        _trendMessage = null;
      });
      return;
    }

    try {
      final provider = context.read<GasStationsProvider>();
      final fuelType = provider.selectedFuelType;

      final rawHistory = await PriceHistoryService().getHistory(
        widget.station.id,
        'month1',
      );
      final history = PriceHistoryService().appendCurrentPrice(
        rawHistory,
        widget.station,
      );
      final metrics = PriceTrendService().analyzeTrend(history, fuelType);

      if (metrics != null) {
        if (mounted) {
          setState(() {
            _trendMetrics = metrics;
            _trendMessage = '';
            _isGeneratingTrend = true;
          });
        }
        final stream = AiCopilotService().getTrendPredictionMessageStream(
          metrics: metrics,
          stationName: widget.station.name,
          fuelType: fuelType,
        );
        stream.listen(
          (chunk) {
            if (mounted) {
              setState(() {
                _trendMessage = chunk;
                _isLoadingTrend = false;
              });
            }
          },
          onDone: () {
            if (mounted) {
              setState(() {
                _isLoadingTrend = false;
                _isGeneratingTrend = false;
              });
            }
          },
          onError: (e) {
            if (mounted) {
              setState(() {
                _isLoadingTrend = false;
                _isGeneratingTrend = false;
              });
            }
          },
        );
      } else {
        if (mounted) {
          setState(() {
            _trendMessage =
                'No disponemos de suficientes datos recientes para predecir la tendencia.';
            _isLoadingTrend = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTrend = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _cacheStore?.close();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tutorial = context.read<TutorialProvider>();

    return Stack(
      children: [
        AppScreen(
          title: 'details'.tr(),
          backgroundColor: theme.colorScheme.surface,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            Consumer<GasStationsProvider>(
              builder: (context, provider, _) {
                final isFavorite = provider.isFavorite(widget.station.id);
                return IconButton(
                  onPressed: () => provider.toggleFavorite(widget.station.id),
                  tooltip: 'your_favorites'.tr(),
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: isFavorite
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
          body: Consumer<GasStationsProvider>(
            builder: (context, provider, _) {
              final isLandscape =
                  MediaQuery.sizeOf(context).width >
                  MediaQuery.sizeOf(context).height;

              if (isLandscape) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Padding(
                        padding: AppDesign.screenPaddingInsets,
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          child: ClipRRect(
                            borderRadius: AppDesign.rounded(
                              AppDesign.cardRadius,
                            ),
                            child: SizedBox.expand(
                              child: _buildMiniMap(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                        child: _buildDetailContent(context, theme, provider),
                      ),
                    ),
                  ],
                );
              }

              return CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: ClipRRect(
                          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
                          child: SizedBox(
                            width: double.infinity,
                            height: 180,
                            child: _buildMiniMap(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    sliver: SliverToBoxAdapter(
                      child: _buildDetailContent(context, theme, provider),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        // Keep the tutorial layer mounted so its spotlight can follow the chart.
        if (widget.showTutorial && widget.station.country == Country.spain)
          Visibility(
            visible: _showTutorialOverlay,
            maintainState: true,
            child: IgnorePointer(
              ignoring: !_showTutorialOverlay,
              child: TutorialOverlayWidget(
                config: TutorialStepConfig(
                  targetKey: _chartKey,
                  titleKey: 'tutorial_step_price_history_title',
                  descriptionKey: 'tutorial_step_price_history_desc',
                  shape: SpotlightShape.roundedRect,
                  padding: 8,
                  tooltipAlign: TooltipAlign.above,
                  requireTapOnTarget: false,
                ),
                stepIndex: tutorial.currentStepIndex,
                totalSteps: tutorial.totalSteps,
                onNext: () {
                  setState(() => _showTutorialOverlay = false);
                  tutorial.nextStep();
                  Navigator.pop(context);
                },
                onSkip: () {
                  setState(() => _showTutorialOverlay = false);
                  tutorial.skipTutorial();
                  Navigator.pop(context);
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDetailContent(
    BuildContext context,
    ThemeData theme,
    GasStationsProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStationInfo(context, theme),
        const SizedBox(height: AppDesign.sectionSpacing),
        _buildPricesSection(theme, provider),
        const SizedBox(height: AppDesign.sectionSpacing),
        _buildSavingsCalculator(context, theme, provider),
        const SizedBox(height: AppDesign.sectionSpacing),
        _buildActionsSection(context, theme),
        const SizedBox(height: AppDesign.sectionSpacing),
        if (widget.station.country == Country.spain ||
            widget.station.country == Country.andorra) ...[
          _buildTrendCard(theme),
          const SizedBox(height: AppDesign.sectionSpacing),
          AppCard(
            key: _chartKey,
            padding: const EdgeInsets.all(16),
            child: HistoricalPriceChartWidget(
              station: widget.station,
              autoFetch: _loadChart,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTrendCard(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    if (!_isCopilotEnabled) return const SizedBox.shrink();
    if (!_trendFetched || (_isLoadingTrend && _trendMetrics == null)) {
      return Shimmer.fromColors(
        baseColor: colorScheme.surfaceContainerHighest,
        highlightColor: colorScheme.surface,
        child: AppCard(
          color: colorScheme.surfaceContainerHighest,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 150,
                      height: 20,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: AppDesign.rounded(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: AppDesign.rounded(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 200,
                      height: 14,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: AppDesign.rounded(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_trendMetrics == null && _trendMessage == null) {
      return const SizedBox.shrink();
    }

    return AppCard(
      color: colorScheme.tertiaryContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_graph_rounded,
              color: colorScheme.onTertiaryContainer,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consejo del Copiloto (IA)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTrendDataRow(theme),
                if (_isLoadingTrend)
                  Shimmer.fromColors(
                    baseColor: colorScheme.surfaceContainerHighest,
                    highlightColor: colorScheme.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 14,
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: AppDesign.rounded(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 200,
                          height: 14,
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: AppDesign.rounded(4),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_trendMessage != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        ..._parseMarkdown(_trendMessage!, theme),
                        if (_isGeneratingTrend)
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: BlinkingCursor(),
                          ),
                      ],
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onTertiaryContainer.withValues(
                        alpha: 0.82,
                      ),
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _parseMarkdown(String text, ThemeData theme) {
    final List<InlineSpan> spans = [];
    final parts = text.split('**');
    for (int i = 0; i < parts.length; i++) {
      if (i % 2 == 1 && i != parts.length - 1) {
        // Bold part
        spans.add(
          TextSpan(
            text: parts[i],
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        );
      } else {
        // Normal part
        String content = parts[i];
        if (i % 2 == 1 && i == parts.length - 1) {
          content = '**$content'; // Unmatched '**' at the end of the string
        }
        if (content.isNotEmpty) {
          spans.add(TextSpan(text: content));
        }
      }
    }
    return spans;
  }

  Widget _buildTrendDataRow(ThemeData theme) {
    if (_trendMetrics == null) return const SizedBox.shrink();

    final metrics = _trendMetrics!;

    String directionStr = '';
    IconData dirIcon;
    Color dirColor;
    if (metrics.trendDirection == 'up') {
      directionStr = '+${metrics.shortTermSlope.toStringAsFixed(4)}€/día';
      dirIcon = Icons.trending_up_rounded;
      dirColor = theme.colorScheme.error;
    } else if (metrics.trendDirection == 'down') {
      directionStr = '${metrics.shortTermSlope.toStringAsFixed(4)}€/día';
      dirIcon = Icons.trending_down_rounded;
      dirColor = AppColors.priceExcellent;
    } else {
      directionStr = 'Estable';
      dirIcon = Icons.trending_flat_rounded;
      dirColor = theme.colorScheme.onSurfaceVariant;
    }

    final String dayName = _getDayName(metrics.bestDayOfWeek);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildChip(theme, dirIcon, directionStr, dirColor),
          _buildChip(
            theme,
            Icons.calendar_today_rounded,
            'Día barato: $dayName',
            theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildChip(ThemeData theme, IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      labelStyle: theme.textTheme.labelSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide(color: color.withValues(alpha: 0.28)),
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    if (weekday >= 1 && weekday <= 7) return days[weekday - 1];
    return '-';
  }

  Widget _buildMiniMap(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final layer = MapLayerConfig.layerAt(_selectedLayerIndex);

    double lat = widget.station.latitude;
    double lng = widget.station.longitude;
    if (!lat.isFinite || !lng.isFinite) {
      lat = 40.4168;
      lng = -3.7038;
    }

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(lat, lng),
            initialZoom: 15,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: layer['url']!,
              userAgentPackageName: 'com.gasofa.app',
              retinaMode: layer['retinaMode'] == 'false'
                  ? false
                  : RetinaMode.isHighDensity(context),
              tileProvider: _cacheStore != null
                  ? CachedTileProvider(store: _cacheStore!)
                  : null,
              evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
            ),
            if (layer['overlayUrl'] != null)
              TileLayer(
                urlTemplate: layer['overlayUrl']!,
                userAgentPackageName: 'com.gasofa.app',
                retinaMode: RetinaMode.isHighDensity(context),
                tileProvider: _cacheStore != null
                    ? CachedTileProvider(store: _cacheStore!)
                    : null,
                evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(lat, lng),
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colorScheme.surface, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.local_gas_station_rounded,
                      color: colorScheme.onPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => _FullScreenMapScreen(
                    station: widget.station,
                    layerIndex: _selectedLayerIndex,
                    cacheStore: _cacheStore,
                  ),
                ),
              );
            },
            tooltip: 'map'.tr(),
            icon: Icon(Icons.fullscreen_rounded, color: colorScheme.onSurface),
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.surfaceContainerHigh,
              foregroundColor: colorScheme.onSurface,
              shape: const CircleBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStationInfo(BuildContext context, ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final logoUrl = BrandService().getLogoUrl(
      widget.station.name,
      countryCode: widget.station.country.code,
    );

    Widget metadataRow(IconData icon, String text) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      );
    }

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'icon_${widget.station.id}',
            child: Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
              child: logoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: logoUrl,
                      fit: BoxFit.contain,
                      errorListener: (_) {},
                      errorWidget: (_, _, _) => Icon(
                        Icons.local_gas_station_rounded,
                        color: colorScheme.onPrimaryContainer,
                        size: 36,
                      ),
                    )
                  : Icon(
                      Icons.local_gas_station_rounded,
                      color: colorScheme.onPrimaryContainer,
                      size: 36,
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScreenHeader(
                  title: widget.station.name,
                  subtitle: widget.station.address,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 12),
                metadataRow(Icons.schedule_rounded, widget.station.schedule),
                if (widget.station.distanceKm != null) ...[
                  const SizedBox(height: 8),
                  metadataRow(
                    Icons.near_me_rounded,
                    widget.station.distanceFormatted,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricesSection(ThemeData theme, GasStationsProvider provider) {
    final selectedFuelType = provider.selectedFuelType;
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'fuel_prices'.tr(), padding: EdgeInsets.zero),
        const SizedBox(height: 12),
        ...FuelType.values.map((fuelType) {
          final officialPrice = widget.station.getOfficialPrice(fuelType);
          final currentPrice = widget.station.getPrice(fuelType);

          // Keep the most liked/newest verified community price as the source.
          final matchingVerified =
              _communityPrices
                  .where(
                    (c) =>
                        c.fuelType == fuelType.name &&
                        (c.isVerified || c.likes >= 3),
                  )
                  .toList()
                ..sort((a, b) {
                  final likesComp = b.likes.compareTo(a.likes);
                  if (likesComp != 0) return likesComp;
                  return b.createdAt.compareTo(a.createdAt);
                });

          final verifiedCommunity = matchingVerified.isNotEmpty
              ? matchingVerified.first
              : null;
          final effectiveOriginalPrice =
              verifiedCommunity?.price ?? currentPrice;
          final hasCommunityPrice =
              verifiedCommunity != null ||
              (officialPrice != null &&
                  effectiveOriginalPrice != null &&
                  (officialPrice - effectiveOriginalPrice).abs() > 0.0001);
          final discountedPrice = provider.getDiscountedPrice(
            widget.station,
            fuelType,
          );
          final isDiscounted = provider.isDiscounted(widget.station, fuelType);
          final isSelected = fuelType == selectedFuelType;
          final displayPrice = discountedPrice ?? effectiveOriginalPrice;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              color: isSelected
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerLow,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.onPrimaryContainer.withValues(
                              alpha: 0.12,
                            )
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                    ),
                    child: FuelBadge(fuel: fuelType, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                fuelType.getLocalizedName(
                                  widget.station.country,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: isSelected
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurface,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                            if (verifiedCommunity != null) ...[
                              const SizedBox(width: 6),
                              Tooltip(
                                message: 'Precio verificado por la comunidad',
                                child: Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: AppColors.priceExcellent,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (hasCommunityPrice &&
                            officialPrice != null &&
                            (effectiveOriginalPrice == null ||
                                (officialPrice - effectiveOriginalPrice).abs() >
                                    0.0001)) ...[
                          Tooltip(
                            message: 'Precio oficial del ministerio',
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Ministerio: ',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '${officialPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else if (isDiscounted &&
                            effectiveOriginalPrice != null) ...[
                          Text(
                            '${effectiveOriginalPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Hero(
                    tag: isSelected
                        ? 'price_${widget.station.id}'
                        : 'no_hero_${fuelType.name}_${widget.station.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        displayPrice != null
                            ? '${displayPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}'
                            : '-',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: isDiscounted
                              ? colorScheme.primary
                              : effectiveOriginalPrice != null
                              ? (isSelected
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurface)
                              : colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        _buildCommunityPricesSection(theme),
      ],
    );
  }

  Widget _buildCommunityPricesSection(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    Future<void> reportPrice() async {
      final result = await ReportPriceDialog.show(context, widget.station);
      if (result != null) {
        _fetchCommunityPrices();
      }
    }

    Future<void> likeReport(CommunityPriceEntity report) async {
      try {
        final updated = await CommunityPriceService().likePrice(report);
        if (mounted) {
          setState(() {
            final index = _communityPrices.indexWhere(
              (c) => c.reportId == updated.reportId,
            );
            if (index != -1) {
              _communityPrices[index] = updated;
            }
          });
        }
      } on CommunityPriceException catch (e) {
        if (mounted) {
          final messageKey = switch (e.type) {
            CommunityPriceErrorType.dailyLimitExceeded =>
              'community_error_daily_limit',
            CommunityPriceErrorType.alreadyVoted =>
              'community_error_already_voted',
            CommunityPriceErrorType.generic => 'community_error_generic',
          };
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                messageKey.tr(),
                style: TextStyle(color: colorScheme.onError),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: colorScheme.error,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'community_error_generic'.tr(),
                style: TextStyle(color: colorScheme.onError),
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: colorScheme.error,
            ),
          );
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        SectionHeader(
          title: 'Precios de la comunidad',
          padding: EdgeInsets.zero,
          trailing: OutlinedButton.icon(
            onPressed: reportPrice,
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: const Text('Reportar precio'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
            ),
          ),
        ),
        if (_communityPrices.isNotEmpty) ...[
          const SizedBox(height: 8),
          ..._communityPrices.map((report) {
            final fuelType = FuelType.values.cast<FuelType?>().firstWhere(
              (f) => f?.name == report.fuelType,
              orElse: () => null,
            );
            final fuelName =
                fuelType?.getLocalizedName(widget.station.country) ??
                report.fuelType;
            final officialPrice = fuelType != null
                ? widget.station.getOfficialPrice(fuelType)
                : null;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                color: colorScheme.surfaceContainerLow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      report.isVerified
                          ? Icons.verified_rounded
                          : Icons.people_outline_rounded,
                      size: 22,
                      color: report.isVerified
                          ? AppColors.priceExcellent
                          : colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                fuelName,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              if (report.isVerified)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.priceExcellent.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: AppDesign.rounded(
                                      AppDesign.chipRadius,
                                    ),
                                  ),
                                  child: Text(
                                    'Verificado por la comunidad',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.priceExcellent,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (officialPrice != null &&
                                  (officialPrice - report.price).abs() > 0.0001)
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Ministerio: ',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${officialPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              Text(
                                '${report.price.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: report.isLikedByMe,
                      onSelected: report.isLikedByMe
                          ? null
                          : (_) {
                              likeReport(report);
                            },
                      avatar: Icon(
                        report.isLikedByMe
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                        color: report.isLikedByMe
                            ? colorScheme.error
                            : colorScheme.onSurfaceVariant,
                      ),
                      label: Text('${report.likes}'),
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      selectedColor: colorScheme.primaryContainer,
                      side: BorderSide(color: colorScheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                      ),
                      labelStyle: theme.textTheme.labelLarge?.copyWith(
                        color: report.isLikedByMe
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else ...[
          const SizedBox(height: 8),
          Text(
            '¿Ves un precio incorrecto? Sé el primero en reportarlo.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSavingsCalculator(
    BuildContext context,
    ThemeData theme,
    GasStationsProvider provider,
  ) {
    final price = widget.station.getPrice(provider.selectedFuelType);
    final highPrice = provider.getHighPriceThreshold(widget.station.country);
    if (price == null || highPrice == null || price >= highPrice) {
      return const SizedBox.shrink();
    }

    final diff = highPrice - price;
    final savedOn50L = diff * 50;
    final colorScheme = theme.colorScheme;

    return AppCard(
      color: colorScheme.secondaryContainer,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.savings_rounded,
              color: colorScheme.onSecondaryContainer,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'savings_calculator_title'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'savings_calculator_desc'.tr(
                    args: [savedOn50L.toStringAsFixed(2)],
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer.withValues(
                      alpha: 0.82,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => _showNavigationOptions(context, theme),
        icon: const Icon(Icons.directions_rounded),
        label: Text('how_to_get_there'.tr()),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          ),
        ),
      ),
    );
  }

  void _showNavigationOptions(BuildContext context, ThemeData theme) {
    final colorScheme = theme.colorScheme;

    Widget navigationTile(
      BuildContext sheetContext,
      IconData icon,
      String title,
      String url,
    ) {
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(icon, color: colorScheme.onPrimaryContainer),
        ),
        title: Text(title),
        shape: RoundedRectangleBorder(
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
        ),
        onTap: () {
          Navigator.pop(sheetContext);
          _launchUrl(url);
        },
      );
    }

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: 'open_with'.tr(), padding: EdgeInsets.zero),
              const SizedBox(height: 8),
              navigationTile(
                context,
                Icons.map_rounded,
                'Google Maps',
                'https://www.google.com/maps/dir/?api=1&destination=${widget.station.latitude},${widget.station.longitude}',
              ),
              navigationTile(
                context,
                Icons.navigation_rounded,
                'Waze',
                'https://waze.com/ul?ll=${widget.station.latitude},${widget.station.longitude}&navigate=yes',
              ),
              navigationTile(
                context,
                Icons.explore_rounded,
                'Apple Maps',
                'https://maps.apple.com/?daddr=${widget.station.latitude},${widget.station.longitude}',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }
}

class _FullScreenMapScreen extends StatelessWidget {
  final GasStation station;
  final int layerIndex;
  final CacheStore? cacheStore;

  const _FullScreenMapScreen({
    required this.station,
    required this.layerIndex,
    this.cacheStore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final layer = MapLayerConfig.layerAt(layerIndex);
    double lat = station.latitude;
    double lng = station.longitude;
    if (!lat.isFinite || !lng.isFinite) {
      lat = 40.4168;
      lng = -3.7038;
    }

    return AppScreen(
      title: station.name,
      backgroundColor: colorScheme.surface,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        tooltip: 'close'.tr(),
        icon: const Icon(Icons.close_rounded),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(lat, lng),
          initialZoom: 16,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: layer['url']!,
            userAgentPackageName: 'com.gasofa.app',
            retinaMode: layer['retinaMode'] == 'false'
                ? false
                : RetinaMode.isHighDensity(context),
            tileProvider: cacheStore != null
                ? CachedTileProvider(store: cacheStore!)
                : null,
            evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
          ),
          if (layer['overlayUrl'] != null)
            TileLayer(
              urlTemplate: layer['overlayUrl']!,
              userAgentPackageName: 'com.gasofa.app',
              retinaMode: RetinaMode.isHighDensity(context),
              tileProvider: cacheStore != null
                  ? CachedTileProvider(store: cacheStore!)
                  : null,
              evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
            ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(lat, lng),
                width: 48,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: colorScheme.surface, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.local_gas_station_rounded,
                    color: colorScheme.onPrimary,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
