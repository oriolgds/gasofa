/// Station detail screen showing all fuel prices and mini map
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../widgets/blinking_cursor.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/gas_station.dart';
import '../models/country.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../config/constants.dart';
import '../widgets/historical_price_chart_widget.dart';
import '../providers/tutorial_provider.dart';
import '../widgets/tutorial_overlay.dart';
import '../services/price_trend_service.dart';
import '../services/ai_copilot_service.dart';
import '../services/price_history_service.dart';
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
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tutorial = context.read<TutorialProvider>();
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return Stack(
      children: [
        // ── Main content ──────────────────────────────────────────────
        Consumer<GasStationsProvider>(
          builder: (context, provider, _) {
            if (isLandscape) {
              // ── Landscape: two-column layout ───────────────────────
              return Scaffold(
                backgroundColor: theme.scaffoldBackgroundColor,
                body: SafeArea(
                  child: Column(
                    children: [
                      // Thin app bar row
                      Container(
                        color: theme.colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withAlpha(51),
                                foregroundColor: theme.colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.station.name,
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Consumer<GasStationsProvider>(
                              builder: (context, provider, _) {
                                final isFav = provider.isFavorite(
                                  widget.station.id,
                                );
                                return IconButton(
                                  onPressed: () => provider.toggleFavorite(
                                    widget.station.id,
                                  ),
                                  icon: Icon(
                                    isFav
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_outline_rounded,
                                    color: isFav
                                        ? Colors.redAccent
                                        : theme.colorScheme.onPrimary,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black.withAlpha(51),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      // Two columns
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left: map filling all the left part
                            Expanded(flex: 5, child: _buildMiniMap(context)),
                            // Divider
                            VerticalDivider(
                              width: 1,
                              color: theme.colorScheme.outlineVariant.withAlpha(
                                80,
                              ),
                            ),
                            // Right: one scrolling column with everything else
                            Expanded(
                              flex: 5,
                              child: SingleChildScrollView(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildStationInfo(context, theme),
                                    const SizedBox(height: 24),
                                    _buildPricesSection(theme, provider),
                                    const SizedBox(height: 16),
                                    _buildSavingsCalculator(
                                      context,
                                      theme,
                                      provider,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildActionsSection(context, theme),
                                    const SizedBox(height: 24),
                                    if (widget.station.country ==
                                            Country.spain ||
                                        widget.station.country ==
                                            Country.andorra) ...[
                                      _buildTrendCard(theme),
                                      const SizedBox(height: 16),
                                      if (_loadChart) ...[
                                        Container(
                                          key: _chartKey,
                                          child: HistoricalPriceChartWidget(
                                            station: widget.station,
                                          ),
                                        ),
                                      ] else
                                        const SizedBox(height: 240),
                                      const SizedBox(height: 16),
                                    ],
                                  ],
                                ),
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

            // ── Portrait: original single-column CustomScrollView ──────
            return Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              body: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // App bar
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    scrolledUnderElevation: 0,
                    surfaceTintColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    flexibleSpace: FlexibleSpaceBar(
                      background: _buildMiniMap(context),
                    ),
                    leading: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withAlpha(51),
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                    ),
                    actions: [
                      Consumer<GasStationsProvider>(
                        builder: (context, provider, _) {
                          final isFav = provider.isFavorite(widget.station.id);
                          return IconButton(
                            onPressed: () =>
                                provider.toggleFavorite(widget.station.id),
                            icon: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_outline_rounded,
                              color: isFav
                                  ? Colors.redAccent
                                  : theme.colorScheme.onPrimary,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withAlpha(51),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),

                  // Content
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStationInfo(context, theme),
                          const SizedBox(height: 24),
                          _buildPricesSection(theme, provider),
                          const SizedBox(height: 24),
                          _buildSavingsCalculator(context, theme, provider),
                          const SizedBox(height: 24),
                          _buildActionsSection(context, theme),
                          const SizedBox(height: 32),
                          if (widget.station.country == Country.spain ||
                              widget.station.country == Country.andorra) ...[
                            _buildTrendCard(theme),
                            const SizedBox(height: 24),
                            if (_loadChart) ...[
                              Container(
                                key: _chartKey,
                                child: HistoricalPriceChartWidget(
                                  station: widget.station,
                                ),
                              ),
                            ] else
                              const SizedBox(height: 300),
                            const SizedBox(height: 20),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        // ── Tutorial overlay layer (always in tree, shown/hidden) ──────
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

  Widget _buildTrendCard(ThemeData theme) {
    if (!_isCopilotEnabled) return const SizedBox.shrink();
    if (!_trendFetched || (_isLoadingTrend && _trendMetrics == null)) {
      return Shimmer.fromColors(
        baseColor: theme.colorScheme.surfaceContainerHighest,
        highlightColor: theme.colorScheme.surface,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Colors.white,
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 200,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer.withAlpha(50),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.tertiary.withAlpha(100)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiary.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_graph_rounded,
              color: theme.colorScheme.tertiary,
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
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTrendDataRow(theme),
                if (_isLoadingTrend)
                  Shimmer.fromColors(
                    baseColor: theme.colorScheme.surfaceContainerHighest,
                    highlightColor: theme.colorScheme.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 200,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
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
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.colorScheme.onSurfaceVariant,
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
              color: theme.colorScheme.onSurface,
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
      dirColor = Colors.redAccent;
    } else if (metrics.trendDirection == 'down') {
      directionStr = '${metrics.shortTermSlope.toStringAsFixed(4)}€/día';
      dirIcon = Icons.trending_down_rounded;
      dirColor = Colors.green;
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    if (weekday >= 1 && weekday <= 7) return days[weekday - 1];
    return '-';
  }

  Widget _buildMiniMap(BuildContext context) {
    final theme = Theme.of(context);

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
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.gasofa.app',
              retinaMode: RetinaMode.isHighDensity(context),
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
                    child: const Icon(
                      Icons.local_gas_station_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Expand button
        Positioned(
          right: 12,
          bottom: 12,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      _FullScreenMapScreen(station: widget.station),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha(230),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.fullscreen_rounded,
                color: theme.colorScheme.onSurface,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStationInfo(BuildContext context, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Hero(
          tag: 'icon_${widget.station.id}',
          child: Builder(
            builder: (context) {
              final logoUrl = BrandService().getLogoUrl(
                widget.station.name,
                countryCode: widget.station.country.code,
              );
              return SizedBox(
                width: 56,
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.all(2),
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
                            size: 36,
                          ),
                        )
                      : Icon(
                          Icons.local_gas_station_rounded,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withAlpha(100),
                          size: 36,
                        ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.station.name,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.station.address,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.station.schedule,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.station.distanceKm != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.near_me_rounded,
                      size: 16,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.station.distanceFormatted,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPricesSection(ThemeData theme, GasStationsProvider provider) {
    final selectedFuelType = provider.selectedFuelType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'fuel_prices'.tr(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        ...FuelType.values.map((fuelType) {
          final officialPrice = widget.station.getOfficialPrice(fuelType);
          final currentPrice = widget.station.getPrice(fuelType);

          // Check if community has verified price (>= 3 likes), picking most liked / newest as tie-breaker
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

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primaryContainer.withAlpha(80)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: theme.colorScheme.primary, width: 2)
                  : Border.all(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
            ),
            child: Row(
              children: [
                Icon(
                  fuelType.icon,
                  size: 20,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        fuelType.getLocalizedName(widget.station.country),
                        style: TextStyle(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      if (verifiedCommunity != null) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: 'Precio verificado por la comunidad',
                          child: Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withAlpha(150),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text:
                                    '${officialPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withAlpha(140),
                                  fontSize: 16,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else if (isDiscounted &&
                        effectiveOriginalPrice != null) ...[
                      Text(
                        '${effectiveOriginalPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant.withAlpha(
                            140,
                          ),
                          fontSize: 16,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Hero(
                      tag: isSelected
                          ? 'price_${widget.station.id}'
                          : 'no_hero_${fuelType.name}_${widget.station.id}',
                      child: Material(
                        type: MaterialType.transparency,
                        child: Text(
                          discountedPrice != null
                              ? '${discountedPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}'
                              : (effectiveOriginalPrice != null
                                    ? '${effectiveOriginalPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}'
                                    : '-'),
                          style: TextStyle(
                            color: isDiscounted
                                ? (theme.brightness == Brightness.dark
                                      ? const Color(0xFF90C0ED)
                                      : const Color(0xFF2C72B8))
                                : (effectiveOriginalPrice != null
                                      ? (isSelected
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.onSurface)
                                      : theme.colorScheme.onSurfaceVariant
                                            .withAlpha(120)),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        _buildCommunityPricesSection(theme),
      ],
    );
  }

  Widget _buildCommunityPricesSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Precios de la comunidad',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final result = await ReportPriceDialog.show(
                  context,
                  widget.station,
                );
                if (result != null) {
                  _fetchCommunityPrices();
                }
              },
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: const Text('Reportar precio'),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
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

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: report.isVerified
                      ? Colors.green.withAlpha(120)
                      : theme.colorScheme.outlineVariant.withAlpha(60),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    report.isVerified
                        ? Icons.verified_rounded
                        : Icons.people_outline_rounded,
                    size: 20,
                    color: report.isVerified
                        ? Colors.green
                        : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              fuelName,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            if (report.isVerified) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withAlpha(30),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Verificado por la comunidad',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            if (officialPrice != null &&
                                (officialPrice - report.price).abs() >
                                    0.0001) ...[
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Ministerio: ',
                                      style: TextStyle(
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withAlpha(150),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${officialPrice.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: theme
                                            .colorScheme
                                            .onSurfaceVariant
                                            .withAlpha(140),
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              '${report.price.toStringAsFixed(3)} ${widget.station.country.priceUnit}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: report.isLikedByMe
                        ? null
                        : () async {
                            try {
                              final updated = await CommunityPriceService()
                                  .likePrice(report);
                              if (mounted) {
                                setState(() {
                                  final idx = _communityPrices.indexWhere(
                                    (c) => c.reportId == updated.reportId,
                                  );
                                  if (idx != -1) {
                                    _communityPrices[idx] = updated;
                                  }
                                });
                              }
                            } on CommunityPriceException catch (e) {
                              if (mounted) {
                                final msgKey = switch (e.type) {
                                  CommunityPriceErrorType.dailyLimitExceeded =>
                                    'community_error_daily_limit',
                                  CommunityPriceErrorType.alreadyVoted =>
                                    'community_error_already_voted',
                                  CommunityPriceErrorType.generic =>
                                    'community_error_generic',
                                };
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(msgKey.tr()),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'community_error_generic'.tr(),
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            }
                          },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: report.isLikedByMe
                            ? theme.colorScheme.primary.withAlpha(40)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: report.isLikedByMe
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            report.isLikedByMe
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: report.isLikedByMe
                                ? Colors.redAccent
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${report.likes}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: report.isLikedByMe
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ] else ...[
          const SizedBox(height: 6),
          Text(
            '¿Ves un precio incorrecto? Sé el primero en reportarlo.',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.priceGood.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.priceGood.withAlpha(50)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.priceGood.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.savings_rounded,
              color: AppColors.priceGood,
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'savings_calculator_desc'.tr(
                    args: [savedOn50L.toStringAsFixed(2)],
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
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
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _showNavigationOptions(context, theme),
            icon: const Icon(Icons.directions_rounded),
            label: Text('how_to_get_there'.tr()),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showNavigationOptions(BuildContext context, ThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'open_with'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(
                Icons.map_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text('Google Maps'),
              onTap: () {
                Navigator.pop(context);
                _launchUrl(
                  'https://www.google.com/maps/dir/?api=1&destination=${widget.station.latitude},${widget.station.longitude}',
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.navigation_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text('Waze'),
              onTap: () {
                Navigator.pop(context);
                _launchUrl(
                  'https://waze.com/ul?ll=${widget.station.latitude},${widget.station.longitude}&navigate=yes',
                );
              },
            ),
            ListTile(
              leading: Icon(
                Icons.explore_rounded,
                color: theme.colorScheme.primary,
              ),
              title: const Text('Apple Maps'),
              onTap: () {
                Navigator.pop(context);
                _launchUrl(
                  'https://maps.apple.com/?daddr=${widget.station.latitude},${widget.station.longitude}',
                );
              },
            ),
            const SizedBox(height: 16),
          ],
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

  const _FullScreenMapScreen({required this.station});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surface.withAlpha(200),
              foregroundColor: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          double lat = station.latitude;
          double lng = station.longitude;
          if (!lat.isFinite || !lng.isFinite) {
            lat = 40.4168;
            lng = -3.7038;
          }

          return FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(lat, lng),
              initialZoom: 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.gasofa.app',
                retinaMode: RetinaMode.isHighDensity(context),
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
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withAlpha(100),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_gas_station_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
