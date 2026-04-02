import 'dart:async';

Future<void> simulateSequentialLoop(List<int> items) async {
  print('Running Sequential Loop...');
  final start = DateTime.now();
  for (var i in items) {
    await Future.delayed(Duration(milliseconds: 200)); // Simulate API fetch
    await Future.delayed(Duration(milliseconds: 50)); // Simulate DB write
  }
  final end = DateTime.now();
  print('Sequential Loop Time: ${end.difference(start).inMilliseconds} ms');
}

Future<void> simulateBatchScatterGather(List<int> items) async {
  print('\nRunning Scatter-Gather Batch...');
  final start = DateTime.now();

  // Scatter (Concurrent API fetches)
  final futures = items.map((i) async {
    await Future.delayed(Duration(milliseconds: 200)); // Simulate API fetch
    return i;
  });

  final results = await Future.wait(futures);

  // Gather (Sequential DB writes)
  for (var r in results) {
    await Future.delayed(Duration(milliseconds: 50)); // Simulate DB write
  }

  final end = DateTime.now();
  print('Scatter-Gather Batch Time: ${end.difference(start).inMilliseconds} ms');
}

void main() async {
  final missingProvinces = [1, 2, 3, 4, 5];
  await simulateSequentialLoop(missingProvinces);
  await simulateBatchScatterGather(missingProvinces);
}
