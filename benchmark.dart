import 'dart:async';
import 'package:http/http.dart' as http;

Future<void> main() async {
  final codes = ['08', '28', '46']; // Barcelona, Madrid, Valencia

  // Sequential
  final startSeq = DateTime.now();
  for (final code in codes) {
    await fetchProvince(code);
  }
  final endSeq = DateTime.now();
  print('Sequential time: ${endSeq.difference(startSeq).inMilliseconds} ms');

  // Concurrent
  final startPar = DateTime.now();
  await Future.wait(codes.map((code) => fetchProvince(code)));
  final endPar = DateTime.now();
  print('Concurrent time: ${endPar.difference(startPar).inMilliseconds} ms');
}

Future<void> fetchProvince(String code) async {
  await http.get(
    Uri.parse(
      'https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestres/FiltroProvincia/$code',
    ),
  );
}
