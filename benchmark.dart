import 'dart:core';

void main() {
  final allProvinces = List.generate(52, (i) => i.toString());
  final alreadyFetchedCodes = List.generate(10, (i) => i.toString());
  final favoriteProvinceCodes = List.generate(5, (i) => (i + 10).toString());
  final _loadedProvinceCodes = Set<String>.from(List.generate(5, (i) => (i + 15).toString()));

  final stopwatch = Stopwatch()..start();

  for (int i = 0; i < 100000; i++) {
    final remainingCodes = allProvinces
        .where(
          (code) =>
              !alreadyFetchedCodes.contains(code) &&
              !favoriteProvinceCodes.contains(code) &&
              !_loadedProvinceCodes.contains(code),
        )
        .toList();
  }

  stopwatch.stop();
  print('Baseline: ${stopwatch.elapsedMilliseconds} ms');

  final stopwatch2 = Stopwatch()..start();

  for (int i = 0; i < 100000; i++) {
    final alreadyFetchedSet = alreadyFetchedCodes.toSet();
    final favoriteSet = favoriteProvinceCodes.toSet();

    final remainingCodes = allProvinces
        .where(
          (code) =>
              !alreadyFetchedSet.contains(code) &&
              !favoriteSet.contains(code) &&
              !_loadedProvinceCodes.contains(code),
        )
        .toList();
  }

  stopwatch2.stop();
  print('Optimized: ${stopwatch2.elapsedMilliseconds} ms');
}
