import 'dart:core';

void main() {
  final query = 'test';
  final items = List.generate(100000, (i) => 'Item $i Test');

  // Warmup
  for (var i = 0; i < 10; i++) {
    int count = 0;
    for (final item in items) {
      if (item.toLowerCase().contains(query.toLowerCase())) {
        count++;
      }
    }
    int count2 = 0;
    final lowerQuery = query.toLowerCase();
    for (final item in items) {
      if (item.toLowerCase().contains(lowerQuery)) {
        count2++;
      }
    }
  }

  // Baseline
  final sw1 = Stopwatch()..start();
  int count1 = 0;
  for (final item in items) {
    if (item.toLowerCase().contains(query.toLowerCase())) {
      count1++;
    }
  }
  sw1.stop();

  // Optimized
  final sw2 = Stopwatch()..start();
  int count2 = 0;
  final lowerQuery = query.toLowerCase();
  for (final item in items) {
    if (item.toLowerCase().contains(lowerQuery)) {
      count2++;
    }
  }
  sw2.stop();

  print('Baseline: ${sw1.elapsedMicroseconds}us, count: $count1');
  print('Optimized: ${sw2.elapsedMicroseconds}us, count: $count2');
}
