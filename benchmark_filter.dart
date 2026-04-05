class GasStation {
  final String name;
  final String brand;
  final String schedule;
  GasStation({required this.name, required this.brand, required this.schedule});
}

void main() {
  final stations = List.generate(100000, (i) => GasStation(
    name: 'Estacion de servicio $i',
    brand: 'Otros',
    schedule: 'L-D: 24H',
  ));

  final query = 'SERVICIO 500';

  // Warmup
  for (int i = 0; i < 10; i++) {
    stations.where((s) => s.name.toLowerCase().contains(query.toLowerCase())).toList();

    final hasQuery = query.isNotEmpty;
    final lowerQuery = hasQuery ? query.toLowerCase() : '';
    stations.where((s) {
      if (!hasQuery) return true;
      return s.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Baseline
  final sw1 = Stopwatch()..start();
  for (int i = 0; i < 100; i++) {
    final result = stations.where((s) {
      if (query.isEmpty) return true;
      return s.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
  sw1.stop();
  print('Baseline: ${sw1.elapsedMilliseconds} ms');

  // Optimized
  final sw2 = Stopwatch()..start();
  for (int i = 0; i < 100; i++) {
    final hasQuery = query.isNotEmpty;
    final lowerQuery = hasQuery ? query.toLowerCase() : '';
    final result = stations.where((s) {
      if (!hasQuery) return true;
      return s.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }
  sw2.stop();
  print('Optimized: ${sw2.elapsedMilliseconds} ms');
}
