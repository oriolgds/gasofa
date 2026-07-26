library;

import 'dart:math';
import '../models/fuel_type.dart';
import '../models/historical_price_entry.dart';

class PriceForecast {
  final DateTime date;
  final double price;
  const PriceForecast(this.date, this.price);
}

class PriceTrendMetrics {
  final double shortTermSlope;
  final double mediumTermSlope;
  final double standardDeviation;
  final double currentPercentile;
  final int bestDayOfWeek;
  final double maxWeeklySavingsPercent;
  final String trendDirection;
  final List<PriceForecast>? forecast;

  const PriceTrendMetrics({
    required this.shortTermSlope,
    required this.mediumTermSlope,
    required this.standardDeviation,
    required this.currentPercentile,
    required this.bestDayOfWeek,
    required this.maxWeeklySavingsPercent,
    required this.trendDirection,
    this.forecast,
  });
}

class PriceTrendService {
  static final PriceTrendService _instance = PriceTrendService._internal();
  factory PriceTrendService() => _instance;
  PriceTrendService._internal();

  PriceTrendMetrics? analyzeTrend(
    List<HistoricalPriceEntry> history,
    FuelType fuelType,
  ) {
    if (history.isEmpty) return null;

    // Filter valid prices
    final validEntries = history
        .where((e) => e.getPrice(fuelType) != null)
        .toList();
    if (validEntries.length < 7) return null; // Need at least some data

    // Sort by date (oldest first for calculations)
    validEntries.sort((a, b) => a.date.compareTo(b.date));

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    // Filter for intervals
    final last30Days = validEntries
        .where((e) => e.date.isAfter(thirtyDaysAgo))
        .toList();
    final last7Days = validEntries
        .where((e) => e.date.isAfter(sevenDaysAgo))
        .toList();

    if (last30Days.isEmpty || last7Days.isEmpty) return null;

    final shortTermSlope = _calculateSlope(last7Days, fuelType);
    final mediumTermSlope = _calculateSlope(last30Days, fuelType);
    final standardDeviation = _calculateStandardDeviation(last30Days, fuelType);
    final currentPercentile = _calculatePercentile(last30Days, fuelType);
    final weeklyStats = _calculateWeeklyStats(last30Days, fuelType);

    // Determine trend direction
    String trendDirection = 'stable';
    // Slope threshold: 0.001 represents a change of 1 tenth of a cent per day
    if (shortTermSlope > 0.001) {
      trendDirection = 'up';
    } else if (shortTermSlope < -0.001) {
      trendDirection = 'down';
    }

    // Calculate financial forecast (Holt's Linear Trend)
    final forecast = _calculateHoltLinearForecast(last30Days, fuelType);

    return PriceTrendMetrics(
      shortTermSlope: shortTermSlope,
      mediumTermSlope: mediumTermSlope,
      standardDeviation: standardDeviation,
      currentPercentile: currentPercentile,
      bestDayOfWeek: weeklyStats.bestDayOfWeek,
      maxWeeklySavingsPercent: weeklyStats.maxSavingsPercent,
      trendDirection: trendDirection,
      forecast: forecast,
    );
  }

  double _calculateSlope(
    List<HistoricalPriceEntry> entries,
    FuelType fuelType,
  ) {
    if (entries.length < 2) return 0.0;

    // x = days since oldest entry in the list
    final baseDate = entries.first.date;

    double sumX = 0;
    double sumY = 0;
    double sumXY = 0;
    double sumX2 = 0;
    int n = entries.length;

    for (final entry in entries) {
      final double x = entry.date.difference(baseDate).inDays.toDouble();
      final double y = entry.getPrice(fuelType)!;
      sumX += x;
      sumY += y;
      sumXY += x * y;
      sumX2 += x * x;
    }

    final double denominator = (n * sumX2) - (sumX * sumX);
    if (denominator == 0) return 0.0;

    return ((n * sumXY) - (sumX * sumY)) / denominator;
  }

  double _calculateStandardDeviation(
    List<HistoricalPriceEntry> entries,
    FuelType fuelType,
  ) {
    if (entries.isEmpty) return 0.0;

    double sum = 0;
    for (final e in entries) {
      sum += e.getPrice(fuelType)!;
    }
    final mean = sum / entries.length;

    double sqDiffSum = 0;
    for (final e in entries) {
      final diff = e.getPrice(fuelType)! - mean;
      sqDiffSum += diff * diff;
    }

    return sqrt(sqDiffSum / entries.length);
  }

  double _calculatePercentile(
    List<HistoricalPriceEntry> entries,
    FuelType fuelType,
  ) {
    if (entries.isEmpty) return 0.0;

    double minPrice = double.infinity;
    double maxPrice = double.negativeInfinity;

    for (final e in entries) {
      final price = e.getPrice(fuelType)!;
      if (price < minPrice) minPrice = price;
      if (price > maxPrice) maxPrice = price;
    }

    if (maxPrice == minPrice) return 0.5; // No variance

    final currentPrice = entries.last.getPrice(fuelType)!;
    return (currentPrice - minPrice) / (maxPrice - minPrice);
  }

  _WeeklyStats _calculateWeeklyStats(
    List<HistoricalPriceEntry> entries,
    FuelType fuelType,
  ) {
    final Map<int, List<double>> pricesByDay = {};
    for (int i = 1; i <= 7; i++) {
      pricesByDay[i] = [];
    }

    for (final e in entries) {
      pricesByDay[e.date.weekday]!.add(e.getPrice(fuelType)!);
    }

    int bestDay = 1;
    double minAvg = double.infinity;
    double maxAvg = double.negativeInfinity;

    for (int i = 1; i <= 7; i++) {
      final prices = pricesByDay[i]!;
      if (prices.isNotEmpty) {
        final avg = prices.reduce((a, b) => a + b) / prices.length;
        if (avg < minAvg) {
          minAvg = avg;
          bestDay = i;
        }
        if (avg > maxAvg) {
          maxAvg = avg;
        }
      }
    }

    double maxSavingsPercent = 0.0;
    if (maxAvg != double.negativeInfinity &&
        minAvg != double.infinity &&
        maxAvg > 0) {
      maxSavingsPercent = ((maxAvg - minAvg) / maxAvg) * 100;
    }

    return _WeeklyStats(bestDay, maxSavingsPercent);
  }

  List<PriceForecast>? _calculateHoltLinearForecast(
    List<HistoricalPriceEntry> entries,
    FuelType fuelType,
  ) {
    if (entries.length < 5) return null;

    // We assume the entries are sorted oldest to newest
    double alpha = 0.5; // Smoothing factor for level
    double beta = 0.3; // Smoothing factor for trend

    double level = entries.first.getPrice(fuelType)!;
    double trend = 0.0;

    // Initialize trend using the first few points
    if (entries.length > 1) {
      trend = entries[1].getPrice(fuelType)! - entries[0].getPrice(fuelType)!;
    }

    for (int i = 1; i < entries.length; i++) {
      double currentPrice = entries[i].getPrice(fuelType)!;
      double lastLevel = level;
      level = alpha * currentPrice + (1 - alpha) * (lastLevel + trend);
      trend = beta * (level - lastLevel) + (1 - beta) * trend;
    }

    // Now generate 5-day forecast
    List<PriceForecast> forecast = [];
    DateTime lastDate = entries.last.date;

    for (int i = 1; i <= 5; i++) {
      double forecastPrice = level + (i * trend);
      forecastPrice = max(0.0, forecastPrice); // Guard against negative prices
      forecast.add(
        PriceForecast(lastDate.add(Duration(days: i)), forecastPrice),
      );
    }

    return forecast;
  }
}

class _WeeklyStats {
  final int bestDayOfWeek;
  final double maxSavingsPercent;
  _WeeklyStats(this.bestDayOfWeek, this.maxSavingsPercent);
}
