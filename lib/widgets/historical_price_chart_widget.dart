import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/historical_price_entity.dart';
import '../providers/gas_stations_provider.dart';
import '../services/price_history_service.dart';

enum ChartInterval { week1, month1, month3, month9, year1, year2, year5 }

class HistoricalPriceChartWidget extends StatefulWidget {
  final GasStation station;

  const HistoricalPriceChartWidget({super.key, required this.station});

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
        final isDark = theme.brightness == Brightness.dark;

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
          baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
          highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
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
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Colors.white, strokeWidth: 1),
                getDrawingVerticalLine: (value) =>
                    FlLine(color: Colors.white, strokeWidth: 1),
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
                          color: Colors.white,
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
                          color: Colors.white,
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
                  color: Colors.white,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withAlpha(100),
                        Colors.white.withAlpha(10),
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
  StreamSubscription<HistoricalPriceResult>? _pricesSubscription;
  List<HistoricalPriceEntity>? _chartData;
  bool _isLoading = false;
  final PriceHistoryService _service = PriceHistoryService();

  @override
  void initState() {
    super.initState();
    _selectedFuels = {
      Provider.of<GasStationsProvider>(context, listen: false).selectedFuelType,
    };
    _fetchData();
  }

  @override
  void dispose() {
    _pricesSubscription?.cancel();
    super.dispose();
  }

  void _fetchData() {
    final today = DateTime.now();
    DateTime start;
    switch (_selectedInterval) {
      case ChartInterval.week1:
        start = today.subtract(const Duration(days: 7));
        break;
      case ChartInterval.month1:
        start = today.subtract(const Duration(days: 30));
        break;
      case ChartInterval.month3:
        start = today.subtract(const Duration(days: 90));
        break;
      case ChartInterval.month9:
        start = today.subtract(const Duration(days: 270));
        break;
      case ChartInterval.year1:
        start = today.subtract(const Duration(days: 365));
        break;
      case ChartInterval.year2:
        start = today.subtract(const Duration(days: 730));
        break;
      case ChartInterval.year5:
        start = today.subtract(const Duration(days: 1825));
        break;
    }
    _pricesSubscription?.cancel();
    setState(() => _isLoading = true);
    _pricesSubscription = _service
        .watchPrices(widget.station, start, today)
        .listen(
          (result) {
            if (mounted) {
              setState(() {
                _chartData = result.data;
                _isLoading = !result.isComplete;
              });
            }
          },
          onDone: () {
            if (mounted) setState(() => _isLoading = false);
          },
          onError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        );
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
  Widget _buildChartContent(ThemeData theme) {
    if (_chartData == null) return const _ChartShimmer();
    return Stack(
      children: [
        _buildChart(_chartData!, _selectedFuels, theme, _selectedInterval, widget.station.country.priceUnit),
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
                    // Always restart fetch: the full-screen view cancelled our
                    // historical_price_chart background fetch token.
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
                        fuel.localizedName
                            .split('Precio ')
                            .last, // Shorter label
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
                      selectedColor: fuel.color,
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
          padding: const EdgeInsets.only(right: 16, top: 24, bottom: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: _buildChartContent(theme),
        ),
      ],
    );
  }
}

Widget _buildChart(
  List<HistoricalPriceEntity> data,
  Set<FuelType> selectedFuels,
  ThemeData theme,
  ChartInterval selectedInterval,
  String priceUnit,
) {
  if (selectedFuels.isEmpty) {
    return Center(child: Text('select_fuel_to_view_chart'.tr()));
  }

  final masterData = data
      .where((e) => selectedFuels.any((f) => _getPrice(e, f) != null))
      .toList();

  if (masterData.isEmpty) {
    return Center(child: Text('no_historical_data'.tr()));
  }

  double minPrice = double.infinity;
  double maxPrice = double.negativeInfinity;
  List<LineChartBarData> lines = [];

  final double minX = masterData.first.date.millisecondsSinceEpoch.toDouble();
  final double maxX = masterData.last.date.millisecondsSinceEpoch.toDouble();
  final double xRange = maxX - minX;

  for (final fuel in selectedFuels) {
    final knownPoints = <FlSpot>[];
    for (final e in masterData) {
      final price = _getPrice(e, fuel);
      if (price != null) {
        knownPoints.add(
          FlSpot(e.date.millisecondsSinceEpoch.toDouble(), price),
        );
        if (price < minPrice) minPrice = price;
        if (price > maxPrice) maxPrice = price;
      }
    }

    if (knownPoints.isEmpty) continue;

    List<FlSpot> spots = [];
    if (knownPoints.length == 1) {
      spots.add(knownPoints.first);
    } else {
      int k = 0;
      final minDate = DateTime.fromMillisecondsSinceEpoch(minX.toInt());
      final maxDate = DateTime.fromMillisecondsSinceEpoch(maxX.toInt());
      DateTime current = minDate;

      while (!current.isAfter(maxDate)) {
        final currentX = current.millisecondsSinceEpoch.toDouble();

        while (k < knownPoints.length - 1 &&
            knownPoints[k].x < currentX - 1000) {
          k++;
        }

        if (k == 0) {
          spots.add(FlSpot(currentX, knownPoints.first.y));
        } else {
          final left = knownPoints[k - 1];
          final right = knownPoints[k];
          if (currentX >= right.x - 1000) {
            spots.add(FlSpot(currentX, right.y));
          } else {
            final double t = (currentX - left.x) / (right.x - left.x);
            final y = left.y + (right.y - left.y) * t;
            spots.add(FlSpot(currentX, y));
          }
        }
        current = DateTime(current.year, current.month, current.day + 1);
      }
    }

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
  }

  if (lines.isEmpty) {
    return Center(child: Text('no_historical_data'.tr()));
  }

  final yRange = maxPrice - minPrice;
  final yPadding = yRange == 0 ? 0.05 : yRange * 0.2;
  minPrice -= yPadding;
  maxPrice += yPadding;

  final double midX = (minX + (maxX == minX ? minX + 86400000 : maxX)) / 2;
  final double midY = (minPrice + maxPrice) / 2;

  return LineChart(
    key: ValueKey('${selectedInterval.name}_${minX}_${maxX}'),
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
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => theme.colorScheme.inverseSurface,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((LineBarSpot touchedSpot) {
              final date = DateTime.fromMillisecondsSinceEpoch(
                touchedSpot.x.toInt(),
              );
              return LineTooltipItem(
                '${date.day}/${date.month}/${date.year}\n${touchedSpot.y.toStringAsFixed(3)} $priceUnit',
                TextStyle(
                  color:
                      touchedSpot.bar.color ??
                      theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
      ),
    ),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeInOutCubic,
  );
}

double? _getPrice(HistoricalPriceEntity entity, FuelType type) {
  switch (type) {
    case FuelType.gasolina95:
      return entity.priceGasolina95;
    case FuelType.gasolina98:
      return entity.priceGasolina98;
    case FuelType.dieselA:
      return entity.priceDieselA;
    case FuelType.dieselB:
      return entity.priceDieselB;
    case FuelType.dieselPremium:
      return entity.priceDieselPremium;
    case FuelType.glp:
      return entity.priceGlp;
    case FuelType.gnc:
      return entity.priceGnc;
  }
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
  StreamSubscription<HistoricalPriceResult>? _pricesSubscription;
  List<HistoricalPriceEntity>? _chartData;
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
    _pricesSubscription?.cancel();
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

  void _fetchData() {
    final today = DateTime.now();
    DateTime start;
    switch (_selectedInterval) {
      case ChartInterval.week1:
        start = today.subtract(const Duration(days: 7));
        break;
      case ChartInterval.month1:
        start = today.subtract(const Duration(days: 30));
        break;
      case ChartInterval.month3:
        start = today.subtract(const Duration(days: 90));
        break;
      case ChartInterval.month9:
        start = today.subtract(const Duration(days: 270));
        break;
      case ChartInterval.year1:
        start = today.subtract(const Duration(days: 365));
        break;
      case ChartInterval.year2:
        start = today.subtract(const Duration(days: 730));
        break;
      case ChartInterval.year5:
        start = today.subtract(const Duration(days: 1825));
        break;
    }
    _pricesSubscription?.cancel();
    setState(() => _isLoading = true);
    _pricesSubscription = _service
        .watchPrices(widget.station, start, today)
        .listen(
          (result) {
            if (mounted) {
              setState(() {
                _chartData = result.data;
                _isLoading = !result.isComplete;
              });
            }
          },
          onDone: () {
            if (mounted) setState(() => _isLoading = false);
          },
          onError: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        );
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
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(
          context,
        ).pop({'interval': _selectedInterval, 'fuels': _selectedFuels});
        return false;
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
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
                                      fuel.localizedName.split('Precio ').last,
                                      style: TextStyle(
                                        color: isSelected
                                            ? theme.colorScheme.onPrimary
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
