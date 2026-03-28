import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/historical_price_entity.dart';
import '../providers/gas_stations_provider.dart';
import '../services/price_history_service.dart';

enum ChartInterval {
  week1, month1, month3, month9, year1, year2, year5
}

class HistoricalPriceChartWidget extends StatefulWidget {
  final GasStation station;

  const HistoricalPriceChartWidget({super.key, required this.station});

  @override
  State<HistoricalPriceChartWidget> createState() => _HistoricalPriceChartWidgetState();
}

class _HistoricalPriceChartWidgetState extends State<HistoricalPriceChartWidget> {
  ChartInterval _selectedInterval = ChartInterval.month1;
  late Future<List<HistoricalPriceEntity>> _pricesFuture;
  final PriceHistoryService _service = PriceHistoryService();

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    final today = DateTime.now();
    DateTime start;
    switch (_selectedInterval) {
      case ChartInterval.week1: start = today.subtract(const Duration(days: 7)); break;
      case ChartInterval.month1: start = today.subtract(const Duration(days: 30)); break;
      case ChartInterval.month3: start = today.subtract(const Duration(days: 90)); break;
      case ChartInterval.month9: start = today.subtract(const Duration(days: 270)); break;
      case ChartInterval.year1: start = today.subtract(const Duration(days: 365)); break;
      case ChartInterval.year2: start = today.subtract(const Duration(days: 730)); break;
      case ChartInterval.year5: start = today.subtract(const Duration(days: 1825)); break;
    }
    setState(() {
      _pricesFuture = _service.getPrices(widget.station.id, start, today);
    });
  }

  String _getIntervalLabel(ChartInterval interval) {
    switch (interval) {
      case ChartInterval.week1: return 'interval_week1'.tr();
      case ChartInterval.month1: return 'interval_month1'.tr();
      case ChartInterval.month3: return 'interval_month3'.tr();
      case ChartInterval.month9: return 'interval_month9'.tr();
      case ChartInterval.year1: return 'interval_year1'.tr();
      case ChartInterval.year2: return 'interval_year2'.tr();
      case ChartInterval.year5: return 'interval_year5'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedFuel = context.watch<GasStationsProvider>().selectedFuelType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'price_history'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => _FullScreenChartScreen(
                      station: widget.station,
                      initialInterval: _selectedInterval,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.fullscreen),
            ),
          ],
        ),
        const SizedBox(height: 16),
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
                      color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
          child: FutureBuilder<List<HistoricalPriceEntity>>(
            future: _pricesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('error_loading_data'.tr()));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text('no_historical_data'.tr()));
              }

              return _buildChart(snapshot.data!, selectedFuel, theme);
            },
          ),
        ),
      ],
    );
  }
}

Widget _buildChart(List<HistoricalPriceEntity> data, FuelType fuelType, ThemeData theme) {
  final validData = data.where((e) => _getPrice(e, fuelType) != null).toList();

  if (validData.isEmpty) {
     return Center(child: Text('no_historical_data'.tr()));
  }

  final spots = validData.asMap().entries.map((entry) {
    final index = entry.key;
    final price = _getPrice(entry.value, fuelType)!;
    return FlSpot(index.toDouble(), price);
  }).toList();

  double minPrice = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
  double maxPrice = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);

  final yRange = maxPrice - minPrice;
  final yPadding = yRange == 0 ? 0.05 : yRange * 0.2;
  minPrice -= yPadding;
  maxPrice += yPadding;

  return LineChart(
    LineChartData(
      minY: minPrice,
      maxY: maxPrice,
      minX: 0,
      maxX: spots.length > 1 ? spots.length.toDouble() - 1 : 1,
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
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: (spots.length / 5).ceilToDouble().clamp(1, double.infinity),
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= 0 && value.toInt() < validData.length) {
                final date = validData[value.toInt()].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '${date.day}/${date.month}',
                     style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                );
              }
              return const Text('');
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
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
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
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => theme.colorScheme.inverseSurface,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((LineBarSpot touchedSpot) {
              final date = validData[touchedSpot.x.toInt()].date;
              return LineTooltipItem(
                '${date.day}/${date.month}/${date.year}\n${touchedSpot.y.toStringAsFixed(3)} €/L',
                TextStyle(color: theme.colorScheme.onInverseSurface, fontWeight: FontWeight.bold),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
      ),
    ),
    duration: const Duration(milliseconds: 250),
  );
}

double? _getPrice(HistoricalPriceEntity entity, FuelType type) {
  switch (type) {
    case FuelType.gasolina95: return entity.priceGasolina95;
    case FuelType.gasolina98: return entity.priceGasolina98;
    case FuelType.dieselA: return entity.priceDieselA;
    case FuelType.dieselB: return entity.priceDieselB;
    case FuelType.dieselPremium: return entity.priceDieselPremium;
    case FuelType.glp: return entity.priceGlp;
    case FuelType.gnc: return entity.priceGnc;
  }
}

class _FullScreenChartScreen extends StatefulWidget {
  final GasStation station;
  final ChartInterval initialInterval;

  const _FullScreenChartScreen({
    required this.station,
    required this.initialInterval,
  });

  @override
  State<_FullScreenChartScreen> createState() => _FullScreenChartScreenState();
}

class _FullScreenChartScreenState extends State<_FullScreenChartScreen> {
  late ChartInterval _selectedInterval;
  late Future<List<HistoricalPriceEntity>> _pricesFuture;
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

  void _fetchData() {
    final today = DateTime.now();
    DateTime start;
    switch (_selectedInterval) {
      case ChartInterval.week1: start = today.subtract(const Duration(days: 7)); break;
      case ChartInterval.month1: start = today.subtract(const Duration(days: 30)); break;
      case ChartInterval.month3: start = today.subtract(const Duration(days: 90)); break;
      case ChartInterval.month9: start = today.subtract(const Duration(days: 270)); break;
      case ChartInterval.year1: start = today.subtract(const Duration(days: 365)); break;
      case ChartInterval.year2: start = today.subtract(const Duration(days: 730)); break;
      case ChartInterval.year5: start = today.subtract(const Duration(days: 1825)); break;
    }
    setState(() {
      _pricesFuture = _service.getPrices(widget.station.id, start, today);
    });
  }

  String _getIntervalLabel(ChartInterval interval) {
    switch (interval) {
      case ChartInterval.week1: return 'interval_week1'.tr();
      case ChartInterval.month1: return 'interval_month1'.tr();
      case ChartInterval.month3: return 'interval_month3'.tr();
      case ChartInterval.month9: return 'interval_month9'.tr();
      case ChartInterval.year1: return 'interval_year1'.tr();
      case ChartInterval.year2: return 'interval_year2'.tr();
      case ChartInterval.year5: return 'interval_year5'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedFuel = context.watch<GasStationsProvider>().selectedFuelType;

    return Scaffold(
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
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.station.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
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
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<HistoricalPriceEntity>>(
                  future: _pricesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('error_loading_data'.tr()));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(child: Text('no_historical_data'.tr()));
                    }

                    return Padding(
                      padding: const EdgeInsets.only(right: 24.0, left: 8.0, bottom: 8.0),
                      child: _buildChart(snapshot.data!, selectedFuel, theme),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
