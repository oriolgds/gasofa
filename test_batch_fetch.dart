import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> main() async {
  final stationId = '12345';

  // Dummy chunks for test
  final chunks = [
    [DateTime(2023, 1, 1), DateTime(2023, 1, 5)],
    [DateTime(2023, 2, 1), DateTime(2023, 2, 5)],
    [DateTime(2023, 3, 1), DateTime(2023, 3, 5)],
  ];

  // Sequential
  final startSeq = DateTime.now();
  for (var chunk in chunks) {
    await fetchChunk(stationId, chunk.first, chunk.last);
  }
  final endSeq = DateTime.now();
  print('Sequential time: ${endSeq.difference(startSeq).inMilliseconds} ms');

  // Concurrent
  final startPar = DateTime.now();
  await Future.wait(chunks.map((chunk) => fetchChunk(stationId, chunk.first, chunk.last)));
  final endPar = DateTime.now();
  print('Concurrent time: ${endPar.difference(startPar).inMilliseconds} ms');
}

Future<void> fetchChunk(String stationId, DateTime start, DateTime end) async {
  final startStr = start.toIso8601String().split('T')[0];
  final endStr = end.toIso8601String().split('T')[0];

  final uri = Uri.parse(
    'https://ioa3g2o76y275q3nmurn2zzn5m0zyxaq.lambda-url.eu-west-3.on.aws/?stationId=$stationId&startDate=$startStr&endDate=$endStr',
  );

  try {
    await http.get(uri);
  } catch (e) {
    print('error');
  }
}
