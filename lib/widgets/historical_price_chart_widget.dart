import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/historical_price_entry.dart';
import '../providers/gas_stations_provider.dart';
import '../services/price_history_service.dart';
import '../services/price_trend_service.dart';
import '../config/design_tokens.dart';
import 'app_ui.dart';

enum ChartInterval { week1, month1, month3, month9, year1, year2, year5 }

class HistoricalPriceChartWidget extends StatefulWidget {
  final GasStation station;
  final bool autoFetch;

  const HistoricalPriceChartWidget({
    super.key,
    required this.station,
    this.autoFetch = true,
  });

  @override
  State<HistoricalPriceChartWidget> createState() =>
      _HistoricalPriceChartWidgetState();
}

class _ChartShimmer extends StatefulWidget {
  const _ChartShimmer();

  @override
  State<_ChartShimmer> createState() => _ChartShimmerState();
}

class _ChartShimmerState extends State<_ChartShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final theme = Theme.of(context);
        final double timeOffset =
            DateTime.now().millisecondsSinceEpoch / 1000.0 * 2.0;
        final List<FlSpot> dummySpots = [];
        for (int i = 0; i <= 20; i++) {
          final double y =
              1.5 +
              0.1 * math.sin(i * 0.5 - timeOffset) +
              0.05 * math.cos(i * 1.2 + timeOffset * 1.5);
          dummySpots.add(FlSpot(i.toDouble(), y));
        }

        return Shimmer.fromColors(
          baseColor: theme.colorScheme.surfaceContainerHigh,
          highlightColor: theme.brightness == Brightness.dark
              ? theme.colorScheme.surfaceContainerHighest
              : theme.colorScheme.surfaceContainerLow,
          child: LineChart(
            LineChartData(
              minY: 1.2,
              maxY: 1.8,
              minX: 0,
              maxX: 20,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                horizontalInterval: 0.15,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.colorScheme.outlineVariant,
                  strokeWidth: 1,
                ),
                getDrawingVerticalLine: (value) => FlLine(
                  color: theme.colorScheme.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 4,
                    getTitlesWidget: (value, meta) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Container(
                          width: 24,
                          height: 12,
                          color: theme.colorScheme.surfaceContainerHighest,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 45,
                    interval: 0.15,
                    getTitlesWidget: (value, meta) {
                      if (value == meta.max || value == meta.min) {
                        return const SizedBox.shrink();
                      }
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 30,
                          height: 12,
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: dummySpots,
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: theme.colorScheme.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary.withAlpha(100),
                        theme.colorScheme.primary.withAlpha(10),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
              lineTouchData: const LineTouchData(handleBuiltInTouches: false),
            ),
          ),
        );
      },
    );
  }
}

class _HistoricalPriceChartWidgetState
    extends State<HistoricalPriceChartWidget> {
  ChartInterval _selectedInterval = ChartInterval.month1;
  late Set<FuelType> _selectedFuels;
  List<HistoricalPriceEntry>? _chartData;
  List<HistoricalPriceEntry>? _trendData;
  bool _isLoading = false;
  String? _error;
  final PriceHistoryService _service = PriceHistoryService();

  @override
  void initState() {
    super.initState();
    _selectedFuels = {
      Provider.of<GasStationsProvider>(context, listen: false).selectedFuelType,
    };
    if (widget.autoFetch) {
      _fetchData();
    } else {
      _chartData = <HistoricalPriceEntry>[];
    }
  }

  @override
  void didUpdateWidget(covariant HistoricalPriceChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.autoFetch && widget.autoFetch && !_isLoading) {
      _fetchData();
    }
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final rawData = await _service.getHistory(
        widget.station.id,
        _selectedInterval.name,
      );
      final data = _service.appendCurrentPrice(rawData, widget.station);

      List<HistoricalPriceEntry>? trendData = data;
      if (_selectedInterval == ChartInterval.week1) {
        final rawTrendData = await _service.getHistory(
          widget.station.id,
          ChartInterval.month1.name,
        );
        trendData = _service.appendCurrentPrice(rawTrendData, widget.station);
      }

      if (mounted) {
        setState(() {
          _chartData = data;
          _trendData = trendData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  String _getIntervalLabel(ChartInterval interval) {
    switch (interval) {
      case ChartInterval.week1:
        return 'interval_week1'.tr();
      case ChartInterval.month1:
        return 'interval_month1'.tr();
      case ChartInterval.month3:
        return 'interval_month3'.tr();
      case ChartInterval.month9:
        return 'interval_month9'.tr();
      case ChartInterval.year1:
        return 'interval_year1'.tr();
      case ChartInterval.year2:
        return 'interval_year2'.tr();
      case ChartInterval.year5:
        return 'interval_year5'.tr();
    }
  }

  Widget _buildChartContent(ThemeData theme) {
    if (_isLoading && _chartData == null) return const _ChartShimmer();
    if (_error != null && _chartData == null) {
      return Center(child: Text('error_loading_data'.tr()));
    }
    if (_chartData == null) return const _ChartShimmer();

    return Stack(
      children: [
        _buildChart(
          _chartData!,
          _selectedFuels,
          theme,
          _selectedInterval,
          widget.station.country.priceUnit,
          _trendData,
        ),
        if (_isLoading)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: Colors.transparent,
              color: theme.colorScheme.primary.withAlpha(150),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'price_history'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: () async {
                final result = await Navigator.of(context)
                    .push<Map<String, dynamic>>(
                      MaterialPageRoute(
                        builder: (context) => _FullScreenChartScreen(
                          station: widget.station,
                          initialInterval: _selectedInterval,
                          initialFuels: _selectedFuels,
                        ),
                      ),
                    );
                if (mounted) {
                  setState(() {
                    if (result != null) {
                      _selectedInterval =
                          result['interval'] ?? _selectedInterval;
                      _selectedFuels = result['fuels'] ?? _selectedFuels;
                    }
                    _fetchData();
                  });
                }
              },
              icon: const Icon(Icons.fullscreen),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: FuelType.values
                .where((f) => widget.station.hasPrice(f))
                .map((fuel) {
                  final isSelected = _selectedFuels.contains(fuel);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(
                        fuel
                            .getLocalizedName(widget.station.country)
                            .split('Precio ')
                            .last, // Shorter label
                        style: TextStyle(
                          color: isSelected
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: fuel.color,
                      checkmarkColor: theme.colorScheme.onSurface,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedFuels.add(fuel);
                          } else {
                            _selectedFuels.remove(fuel);
                          }
                        });
                      },
                    ),
                  );
                })
                .toList(),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ChartInterval.values.map((interval) {
              final isSelected = interval == _selectedInterval;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(
                    _getIntervalLabel(interval),
                    style: TextStyle(
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  onSelected: (bool selected) {
                    if (selected && _selectedInterval != interval) {
                      _selectedInterval = interval;
                      _fetchData();
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 300,
          padding: EdgeInsets.only(
            right: AppDesign.controlRadius,
            top: AppDesign.sectionSpacing,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: AppDesign.rounded(AppDesign.cardRadius),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: _buildChartContent(theme),
        ),
      ],
    );
  }
}

Widget _buildChart(
  List<HistoricalPriceEntry> data,
  Set<FuelType> selectedFuels,
  ThemeData theme,
  ChartInterval selectedInterval,
  String priceUnit, [
  List<HistoricalPriceEntry>? trendData,
]) {
  if (selectedFuels.isEmpty) {
    return Center(child: Text('select_fuel_to_view_chart'.tr()));
  }

  final masterData = data
      .where((e) => selectedFuels.any((f) => e.getPrice(f) != null))
      .toList();

  if (masterData.isEmpty) {
    return Center(child: Text('no_historical_data'.tr()));
  }

  double minPrice = double.infinity;
  double maxPrice = double.negativeInfinity;
  List<LineChartBarData> lines = [];

  final double minX = masterData.first.date.millisecondsSinceEpoch.toDouble();
  double maxX = masterData.last.date.millisecondsSinceEpoch.toDouble();

  for (final fuel in selectedFuels) {
    final knownPoints = <FlSpot>[];
    for (final e in masterData) {
      final price = e.getPrice(fuel);
      if (price != null) {
        knownPoints.add(
          FlSpot(e.date.millisecondsSinceEpoch.toDouble(), price),
        );
        if (price < minPrice) minPrice = price;
        if (price > maxPrice) maxPrice = price;
      }
    }

    if (knownPoints.isEmpty) continue;

    List<FlSpot> spots = knownPoints;

    lines.add(
      LineChartBarData(
        spots: spots,
        isCurved: true,
        preventCurveOverShooting: true,
        color: fuel.color,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(
          show: selectedFuels.length == 1,
          gradient: LinearGradient(
            colors: [fuel.color.withAlpha(100), fuel.color.withAlpha(10)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );

    // FORECAST
    if (selectedInterval == ChartInterval.week1 ||
        selectedInterval == ChartInterval.month1 ||
        selectedInterval == ChartInterval.month3) {
      final metrics = PriceTrendService().analyzeTrend(trendData ?? data, fuel);
      if (metrics != null && metrics.forecast != null) {
        final forecast = metrics.forecast!;
        if (forecast.isNotEmpty) {
          final lastPoint = knownPoints.isNotEmpty ? knownPoints.last : null;

          List<FlSpot> forecastSpots = [];
          if (lastPoint != null) {
            forecastSpots.add(lastPoint);
          }

          for (final p in forecast) {
            final double fx = p.date.millisecondsSinceEpoch.toDouble();
            final double fy = p.price;
            forecastSpots.add(FlSpot(fx, fy));
            if (fy < minPrice) minPrice = fy;
            if (fy > maxPrice) maxPrice = fy;
          }

          final double futureMaxX = forecast.last.date.millisecondsSinceEpoch
              .toDouble();
          if (futureMaxX > maxX) {
            maxX = futureMaxX;
          }

          lines.add(
            LineChartBarData(
              spots: forecastSpots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: theme.colorScheme.onSurfaceVariant, // Theme-aware forecast
              barWidth: 3,
              isStrokeCapRound: true,
              dashArray: [5, 5], // Dashed line
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
          );
        }
      }
    }
  }

  if (lines.isEmpty) {
    return Center(child: Text('no_historical_data'.tr()));
  }

  final double xRange = maxX - minX;
  final yRange = maxPrice - minPrice;
  final yPadding = yRange == 0 ? 0.05 : yRange * 0.2;
  minPrice -= yPadding;
  maxPrice += yPadding;

  final double midX = (minX + (maxX == minX ? minX + 86400000 : maxX)) / 2;
  final double midY = (minPrice + maxPrice) / 2;

  return LineChart(
    key: ValueKey('${selectedInterval.name}_${minX}_$maxX'),
    LineChartData(
      baselineX: midX,
      baselineY: midY,
      minY: minPrice,
      maxY: maxPrice,
      minX: minX,
      maxX: maxX == minX ? minX + 86400000 : maxX,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: yRange == 0 ? 1 : yRange / 4,
        getDrawingHorizontalLine: (value) => FlLine(
          color: theme.colorScheme.outlineVariant.withAlpha(50),
          strokeWidth: 1,
        ),
        getDrawingVerticalLine: (value) => FlLine(
          color: theme.colorScheme.outlineVariant.withAlpha(50),
          strokeWidth: 1,
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: (xRange / 5).clamp(86400000.0, double.infinity),
            getTitlesWidget: (value, meta) {
              final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
              String label;
              if (selectedInterval == ChartInterval.year5) {
                label = '${date.year}';
              } else if (selectedInterval == ChartInterval.year1 ||
                  selectedInterval == ChartInterval.year2) {
                label = '${date.month}/${date.year.toString().substring(2)}';
              } else {
                label = '${date.day}/${date.month}';
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 45,
            interval: yRange == 0 ? 1 : yRange / 4,
            getTitlesWidget: (value, meta) {
              if (value == meta.max || value == meta.min) {
                return const SizedBox.shrink();
              }
              return Text(
                value.toStringAsFixed(3),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: lines,
      lineTouchData: LineTouchData(
        getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
          final isForecast =
              barData.dashArray != null && barData.dashArray!.isNotEmpty;
          final double maxDataX = masterData.last.date.millisecondsSinceEpoch
              .toDouble();

          return spotIndexes.map((spotIndex) {
            final spot = barData.spots[spotIndex];

            // If this is a forecast spot at or before today's actual data date,
            // suppress indicator so it does not draw a grey dot over today's fuel-colored data dot.
            if (isForecast) {
              if (spot.x <= maxDataX + 43200000) {
                return TouchedSpotIndicatorData(
                  const FlLine(color: Colors.transparent, strokeWidth: 0),
                  const FlDotData(show: false),
                );
              }
              return TouchedSpotIndicatorData(
                FlLine(
                  color: theme.colorScheme.onSurfaceVariant,
                  strokeWidth: 1.5,
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 6,
                      color: theme.colorScheme.onSurfaceVariant,
                      strokeWidth: 2,
                      strokeColor: theme.colorScheme.surface,
                    );
                  },
                ),
              );
            }

            final color = barData.color ?? theme.colorScheme.primary;
            return TouchedSpotIndicatorData(
              FlLine(color: color.withAlpha(150), strokeWidth: 1.5),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: color,
                    strokeWidth: 2,
                    strokeColor: theme.colorScheme.surface,
                  );
                },
              ),
            );
          }).toList();
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => theme.colorScheme.inverseSurface,
          getTooltipItems: (touchedSpots) {
            if (touchedSpots.isEmpty) return [];

            // Separate actual data spots (solid lines) from prediction spots (dashed lines).
            final dataSpots = <LineBarSpot>[];
            final forecastSpots = <LineBarSpot>[];

            for (final spot in touchedSpots) {
              if (spot.bar.dashArray != null &&
                  spot.bar.dashArray!.isNotEmpty) {
                forecastSpots.add(spot);
              } else {
                dataSpots.add(spot);
              }
            }

            // Max data X is the latest historical date (e.g. Today 1/8)
            double maxDataX = 0;
            if (dataSpots.isNotEmpty) {
              maxDataX = dataSpots.map((s) => s.x).reduce(math.max);
            }

            // Check if touch is in the future/forecast region (> 12h past max data date)
            final futureForecastSpots = forecastSpots
                .where((s) => s.x > maxDataX + 43200000)
                .toList();

            final Set<LineBarSpot> keptSpots = {};

            if (futureForecastSpots.isNotEmpty) {
              // User touched in the prediction region (e.g. 2/8, 3/8...).
              // Keep prediction spots for that target future date, filter out solid line endpoint fallbacks.
              final double targetX = futureForecastSpots.first.x;
              for (final s in forecastSpots) {
                if ((s.x - targetX).abs() < 43200000) {
                  keptSpots.add(s);
                }
              }
            } else if (dataSpots.isNotEmpty) {
              // User touched in the data region (past days up to today 1/8).
              // Keep data spots matching the touched historical date, filter out prediction spots.
              final double targetX = dataSpots.first.x;
              for (final s in dataSpots) {
                if ((s.x - targetX).abs() < 43200000) {
                  keptSpots.add(s);
                }
              }
            } else {
              keptSpots.addAll(touchedSpots);
            }

            final seen = <String>{};
            final result = <LineTooltipItem?>[];

            for (final touchedSpot in touchedSpots) {
              if (!keptSpots.contains(touchedSpot)) {
                result.add(null);
                continue;
              }

              final key = '${touchedSpot.x}_${touchedSpot.y}';
              if (seen.contains(key)) {
                result.add(null);
                continue;
              }
              seen.add(key);

              final date = DateTime.fromMillisecondsSinceEpoch(
                touchedSpot.x.toInt(),
              );
              result.add(
                LineTooltipItem(
                  '${date.day}/${date.month}/${date.year}\n${touchedSpot.y.toStringAsFixed(3)} $priceUnit',
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }
            return result;
          },
        ),
        handleBuiltInTouches: true,
      ),
    ),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeInOutCubic,
  );
}

class _FullScreenChartScreen extends StatefulWidget {
  final GasStation station;
  final ChartInterval initialInterval;
  final Set<FuelType> initialFuels;

  const _FullScreenChartScreen({
    required this.station,
    required this.initialInterval,
    required this.initialFuels,
  });

  @override
  State<_FullScreenChartScreen> createState() => _FullScreenChartScreenState();
}

class _FullScreenChartScreenState extends State<_FullScreenChartScreen> {
  late ChartInterval _selectedInterval;
  late Set<FuelType> _selectedFuels;
  List<HistoricalPriceEntry>? _chartData;
  List<HistoricalPriceEntry>? _trendData;
  bool _isLoading = false;
  final PriceHistoryService _service = PriceHistoryService();

  @override
  void initState() {
    super.initState();
    // Set landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    // Hide status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _selectedInterval = widget.initialInterval;
    _selectedFuels = Set.from(widget.initialFuels);
    _fetchData();
  }

  @override
  void dispose() {
    // Restore orientations and status bar
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);

    try {
      final rawData = await _service.getHistory(
        widget.station.id,
        _selectedInterval.name,
      );
      final data = _service.appendCurrentPrice(rawData, widget.station);

      List<HistoricalPriceEntry>? trendData = data;
      if (_selectedInterval == ChartInterval.week1) {
        final rawTrendData = await _service.getHistory(
          widget.station.id,
          ChartInterval.month1.name,
        );
        trendData = _service.appendCurrentPrice(rawTrendData, widget.station);
      }

      if (mounted) {
        setState(() {
          _chartData = data;
          _trendData = trendData;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getIntervalLabel(ChartInterval interval) {
    switch (interval) {
      case ChartInterval.week1:
        return 'interval_week1'.tr();
      case ChartInterval.month1:
        return 'interval_month1'.tr();
      case ChartInterval.month3:
        return 'interval_month3'.tr();
      case ChartInterval.month9:
        return 'interval_month9'.tr();
      case ChartInterval.year1:
        return 'interval_year1'.tr();
      case ChartInterval.year2:
        return 'interval_year2'.tr();
      case ChartInterval.year5:
        return 'interval_year5'.tr();
    }
  }

  /// Shows cached data immediately; overlays a progress bar while more loads.
  Widget _buildFullChartContent(ThemeData theme) {
    if (_chartData == null) return const _ChartShimmer();
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 24.0, left: 8.0, bottom: 8.0),
          child: _buildChart(
            _chartData!,
            _selectedFuels,
            theme,
            _selectedInterval,
            widget.station.country.priceUnit,
            _trendData,
          ),
        ),
        if (_isLoading)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              minHeight: 2,
              backgroundColor: Colors.transparent,
              color: theme.colorScheme.primary.withAlpha(150),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Use WillPopScope to effectively return the result on hardware back button
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(
          context,
        ).pop({'interval': _selectedInterval, 'fuels': _selectedFuels});
      },
      child: AppScreen(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: AppDesign.cardPadding,
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop({
                        'interval': _selectedInterval,
                        'fuels': _selectedFuels,
                      }),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<ChartInterval>(
                      value: _selectedInterval,
                      items: ChartInterval.values.map((interval) {
                        return DropdownMenuItem(
                          value: interval,
                          child: Text(_getIntervalLabel(interval)),
                        );
                      }).toList(),
                      onChanged: (ChartInterval? value) {
                        if (value != null && value != _selectedInterval) {
                          setState(() {
                            _selectedInterval = value;
                            _fetchData();
                          });
                        }
                      },
                      underline: const SizedBox(),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: FuelType.values
                              .where((f) => widget.station.hasPrice(f))
                              .map((fuel) {
                                final isSelected = _selectedFuels.contains(
                                  fuel,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: FilterChip(
                                    label: Text(
                                      fuel
                                          .getLocalizedName(
                                            widget.station.country,
                                          )
                                          .split('Precio ')
                                          .last,
                                      style: TextStyle(
                                        color: isSelected
                                            ? theme.colorScheme.onSurface
                                            : theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: 12,
                                      ),
                                    ),
                                    selected: isSelected,
                                    selectedColor: fuel.color,
                                    checkmarkColor: theme.colorScheme.onSurface,
                                    backgroundColor: theme
                                        .colorScheme
                                        .surfaceContainerHighest,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (bool selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedFuels.add(fuel);
                                        } else {
                                          _selectedFuels.remove(fuel);
                                        }
                                      });
                                    },
                                  ),
                                );
                              })
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildFullChartContent(theme)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
