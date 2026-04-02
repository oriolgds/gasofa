// Create a fake FuelType
enum FuelType { gasolina95, diesel }

class GasStation {
  final String id;
  final Map<FuelType, double?> prices;

  GasStation({required this.id, required this.prices});

  double? getPrice(FuelType fuelType) => prices[fuelType];
}

class MockGasStationsProvider {
  List<GasStation> _stations = [];
  FuelType _selectedFuelType = FuelType.gasolina95;

  // Cached values
  double? _cachedMinPrice;
  double? _cachedMaxPrice;

  void setStations(List<GasStation> stations) {
    _stations = stations;
    _invalidatePriceCache();
  }

  void setFuelType(FuelType fuelType) {
    _selectedFuelType = fuelType;
    _invalidatePriceCache();
  }

  void _invalidatePriceCache() {
    _cachedMinPrice = null;
    _cachedMaxPrice = null;
  }

  void _calculateGlobalPriceBounds() {
    if (_stations.isEmpty) {
      _cachedMinPrice = 0.5;
      _cachedMaxPrice = 3.0;
      return;
    }

    double minP = double.infinity;
    double maxP = -double.infinity;

    for (final s in _stations) {
      final price = s.getPrice(_selectedFuelType);
      if (price != null) {
        if (price < minP) minP = price;
        if (price > maxP) maxP = price;
      }
    }

    _cachedMinPrice = minP == double.infinity ? 0.5 : minP;
    _cachedMaxPrice = maxP == -double.infinity ? 3.0 : maxP;
  }

  // --- Current Implementation ---
  double get globalMinPriceAvailable_Current {
    if (_stations.isEmpty) return 0.5;
    double minPrice = double.infinity;
    for (final s in _stations) {
      final price = s.getPrice(_selectedFuelType);
      if (price != null && price < minPrice) {
        minPrice = price;
      }
    }
    return minPrice == double.infinity ? 0.5 : minPrice;
  }

  double get globalMaxPriceAvailable_Current {
    if (_stations.isEmpty) return 3.0;
    double maxPrice = -double.infinity;
    for (final s in _stations) {
      final price = s.getPrice(_selectedFuelType);
      if (price != null && price > maxPrice) {
        maxPrice = price;
      }
    }
    return maxPrice == -double.infinity ? 3.0 : maxPrice;
  }

  // --- Optimized Implementation ---
  double get globalMinPriceAvailable_Optimized {
    if (_cachedMinPrice == null) {
      _calculateGlobalPriceBounds();
    }
    return _cachedMinPrice!;
  }

  double get globalMaxPriceAvailable_Optimized {
    if (_cachedMaxPrice == null) {
      _calculateGlobalPriceBounds();
    }
    return _cachedMaxPrice!;
  }
}

void main() {
  final provider = MockGasStationsProvider();

  // Set up dummy stations (12000 is realistic for Spain)
  final stations = List.generate(12000, (i) => GasStation(
    id: 'station_$i',
    prices: {
      FuelType.gasolina95: 1.0 + (i % 100) / 100, // Prices between 1.00 and 1.99
    },
  ));

  provider.setStations(stations);

  // Warmup Current
  for (int i = 0; i < 1000; i++) {
    provider.globalMinPriceAvailable_Current;
    provider.globalMaxPriceAvailable_Current;
  }

  // Benchmark Current
  final swCurrent = Stopwatch()..start();
  for (int i = 0; i < 10000; i++) {
    provider.globalMinPriceAvailable_Current;
    provider.globalMaxPriceAvailable_Current;
  }
  swCurrent.stop();

  // Warmup Optimized
  for (int i = 0; i < 1000; i++) {
    provider.globalMinPriceAvailable_Optimized;
    provider.globalMaxPriceAvailable_Optimized;
  }

  // Benchmark Optimized
  final swOptimized = Stopwatch()..start();
  for (int i = 0; i < 10000; i++) {
    provider.globalMinPriceAvailable_Optimized;
    provider.globalMaxPriceAvailable_Optimized;
  }
  swOptimized.stop();

  print('Current Implementation:   ${swCurrent.elapsedMilliseconds} ms (for 10000 calls)');
  print('Optimized Implementation: ${swOptimized.elapsedMilliseconds} ms (for 10000 calls)');
  print('Improvement:              ${(swCurrent.elapsedMilliseconds / swOptimized.elapsedMilliseconds).toStringAsFixed(1)}x faster');
}
