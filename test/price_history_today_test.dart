import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/models/fuel_type.dart';
import 'package:gasofa/models/gas_station.dart';
import 'package:gasofa/models/historical_price_entry.dart';
import 'package:gasofa/services/price_history_service.dart';
import 'package:gasofa/services/price_trend_service.dart';

void main() {
  group('PriceHistoryService.appendCurrentPrice', () {
    final testStation = GasStation(
      id: '1234',
      name: 'Test Station',
      address: 'Test Address',
      postalCode: '08001',
      locality: 'Barcelona',
      municipality: 'Barcelona',
      province: 'Barcelona',
      municipioId: '100',
      latitude: 41.38,
      longitude: 2.17,
      schedule: '24H',
      prices: {
        FuelType.gasolina95: 1.625,
        FuelType.dieselA: 1.550,
      },
    );

    test('appends current day price when history ends yesterday', () {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
      final twoDaysAgo = yesterday.subtract(const Duration(days: 1));

      final history = [
        HistoricalPriceEntry(date: twoDaysAgo, g95: 1.600, diesel: 1.520),
        HistoricalPriceEntry(date: yesterday, g95: 1.610, diesel: 1.530),
      ];

      final service = PriceHistoryService();
      final updated = service.appendCurrentPrice(history, testStation);

      expect(updated.length, 3);
      final todayEntry = updated.last;
      final todayDate = DateTime(now.year, now.month, now.day);
      expect(todayEntry.date, todayDate);
      expect(todayEntry.g95, 1.625);
      expect(todayEntry.diesel, 1.550);
    });

    test('updates existing entry if today is already in history', () {
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);

      final history = [
        HistoricalPriceEntry(date: todayDate, g95: 1.600, diesel: 1.500),
      ];

      final service = PriceHistoryService();
      final updated = service.appendCurrentPrice(history, testStation);

      expect(updated.length, 1);
      expect(updated.first.g95, 1.625);
      expect(updated.first.diesel, 1.550);
    });

    test('Holt linear forecast starts from tomorrow when today is included', () {
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);

      List<HistoricalPriceEntry> history = [];
      for (int i = 30; i >= 1; i--) {
        history.add(
          HistoricalPriceEntry(
            date: todayDate.subtract(Duration(days: i)),
            g95: 1.50 + (30 - i) * 0.005,
          ),
        );
      }

      final service = PriceHistoryService();
      final historyWithToday = service.appendCurrentPrice(history, testStation);

      expect(historyWithToday.last.date, todayDate);

      final metrics = PriceTrendService().analyzeTrend(historyWithToday, FuelType.gasolina95);
      expect(metrics, isNotNull);
      expect(metrics!.forecast, isNotNull);
      expect(metrics.forecast!.length, 5);

      final tomorrow = todayDate.add(const Duration(days: 1));
      expect(metrics.forecast!.first.date, tomorrow);
    });
  });
}
