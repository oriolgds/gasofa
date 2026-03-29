import 'dart:math';

class GasStation {
  final String id;
  final String name;
  final String brand;
  final Map<String, double> prices;
  double? distanceKm;

  GasStation({
    required this.id,
    required this.name,
    required this.brand,
    required this.prices,
    this.distanceKm,
  });

  bool hasPrice(String fuelType) => prices.containsKey(fuelType);
}

void main() {
  // Generate dummy data
  final random = Random(42);
  final List<GasStation> stations = List.generate(50000, (index) {
    return GasStation(
      id: index.toString(),
      name: 'Station Name $index ${random.nextInt(100) == 0 ? "Target" : ""}',
      brand: 'Brand ${index % 5}',
      prices: {'gasolina95': 1.5 + random.nextDouble()},
    );
  });

  const searchQuery = 'tArGeT';
  final selectedBrands = <String>{}; // Empty to skip brand check

  print('Warming up...');
  for (int i = 0; i < 10; i++) {
    _runUnoptimized(stations, searchQuery, selectedBrands);
    _runOptimized(stations, searchQuery, selectedBrands);
  }

  print('Benchmarking Unoptimized...');
  final unoptimizedSw = Stopwatch()..start();
  for (int i = 0; i < 100; i++) {
    _runUnoptimized(stations, searchQuery, selectedBrands);
  }
  unoptimizedSw.stop();
  final unoptimizedTime = unoptimizedSw.elapsedMilliseconds;

  print('Benchmarking Optimized...');
  final optimizedSw = Stopwatch()..start();
  for (int i = 0; i < 100; i++) {
    _runOptimized(stations, searchQuery, selectedBrands);
  }
  optimizedSw.stop();
  final optimizedTime = optimizedSw.elapsedMilliseconds;

  print('Unoptimized Time: ${unoptimizedTime}ms');
  print('Optimized Time: ${optimizedTime}ms');

  if (unoptimizedTime > 0) {
    final improvement = ((unoptimizedTime - optimizedTime) / unoptimizedTime) * 100;
    print('Improvement: ${improvement.toStringAsFixed(2)}%');
  }
}

List<GasStation> _runUnoptimized(List<GasStation> stations, String _searchQuery, Set<String> _selectedBrands) {
  return stations.where((s) {
    if (!s.hasPrice('gasolina95')) return false;
    if (_selectedBrands.isNotEmpty && !_selectedBrands.contains(s.brand)) return false;
    if (_searchQuery.isEmpty) return true;
    return s.name.toLowerCase().contains(_searchQuery.toLowerCase());
  }).toList();
}

List<GasStation> _runOptimized(List<GasStation> stations, String _searchQuery, Set<String> _selectedBrands) {
  final lowerSearchQuery = _searchQuery.toLowerCase();
  return stations.where((s) {
    if (!s.hasPrice('gasolina95')) return false;
    if (_selectedBrands.isNotEmpty && !_selectedBrands.contains(s.brand)) return false;
    if (_searchQuery.isEmpty) return true;
    return s.name.toLowerCase().contains(lowerSearchQuery);
  }).toList();
}
