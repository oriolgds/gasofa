/// Italy fuel price adapter using MIMIT open data CSVs
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import 'fuel_api_adapter.dart';

class ItalyAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.italy;

  static const _anagraficaUrl =
      'https://www.mimit.gov.it/images/exportCSV/anagrafica_impianti_attivi.csv';
  static const _prezziUrl =
      'https://www.mimit.gov.it/images/exportCSV/prezzo_alle_8.csv';

  @override
  Future<List<GasStation>> fetchAllStations() async {
    final results = await Future.wait([
      http.get(Uri.parse(_anagraficaUrl)),
      http.get(Uri.parse(_prezziUrl)),
    ]);

    if (results[0].statusCode != 200) {
      throw Exception('Italy anagrafica CSV error: ${results[0].statusCode}');
    }
    if (results[1].statusCode != 200) {
      throw Exception('Italy prezzi CSV error: ${results[1].statusCode}');
    }

    final stationMap = _parseAnagrafica(utf8.decode(results[0].bodyBytes));
    _parsePrezzi(utf8.decode(results[1].bodyBytes), stationMap);

    final stations = <GasStation>[];
    for (final entry in stationMap.entries) {
      final info = entry.value;
      if (info.latitude == 0.0 || info.longitude == 0.0) continue;
      if (info.prices.values.every((p) => p == null)) continue;

      stations.add(GasStation(
        id: 'IT-${entry.key}',
        name: info.brand.isNotEmpty ? info.brand : (info.owner ?? 'Stazione'),
        address: info.address,
        postalCode: '',
        locality: info.comune,
        municipality: info.comune,
        province: info.provincia,
        municipioId: '',
        latitude: info.latitude,
        longitude: info.longitude,
        schedule: '',
        prices: Map.from(info.prices),
        country: Country.italy,
      ));
    }

    if (kDebugMode) {
      debugPrint('ItalyAdapter: loaded ${stations.length} stations');
    }
    return stations;
  }

  Map<String, _ItalyStation> _parseAnagrafica(String csv) {
    final map = <String, _ItalyStation>{};
    final lines = csv.split('\n');
    if (lines.isEmpty) return map;
    final delimiter = lines.first.contains('|') ? '|' : ';';

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final f = line.split(delimiter);
      if (f.length < 10) continue;
      final id = f[0].trim();
      if (id.isEmpty) continue;

      map[id] = _ItalyStation(
        owner: f.length > 1 ? f[1].trim() : '',
        brand: f.length > 2 ? f[2].trim() : '',
        address: f.length > 5 ? f[5].trim() : '',
        comune: f.length > 6 ? f[6].trim() : '',
        provincia: f.length > 7 ? f[7].trim() : '',
        latitude: _coord(f.length > 8 ? f[8].trim() : ''),
        longitude: _coord(f.length > 9 ? f[9].trim() : ''),
      );
    }
    return map;
  }

  void _parsePrezzi(String csv, Map<String, _ItalyStation> stationMap) {
    final lines = csv.split('\n');
    if (lines.isEmpty) return;
    final delimiter = lines.first.contains('|') ? '|' : ';';

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      final f = line.split(delimiter);
      if (f.length < 4) continue;

      final station = stationMap[f[0].trim()];
      if (station == null) continue;

      final fuelType = _mapFuel(f[1].trim());
      if (fuelType == null) continue;

      final price = double.tryParse(f[2].trim().replaceAll(',', '.'));
      if (price == null || price <= 0) continue;

      final isSelf = f[3].trim() == '1';
      final existing = station.prices[fuelType];
      if (existing == null || (isSelf && price < existing)) {
        station.prices[fuelType] = price;
      }
    }
  }

  static FuelType? _mapFuel(String name) {
    final l = name.toLowerCase();
    if (l.contains('benzina')) return FuelType.gasolina95;
    if (l.contains('gasolio') || l.contains('diesel')) return FuelType.dieselA;
    if (l == 'gpl') return FuelType.glp;
    if (l.contains('metano') || l.contains('gnl')) return FuelType.gnc;
    return null;
  }

  static double _coord(String s) =>
      s.isEmpty ? 0.0 : (double.tryParse(s.replaceAll(',', '.')) ?? 0.0);
}

class _ItalyStation {
  final String? owner;
  final String brand;
  final String address;
  final String comune;
  final String provincia;
  final double latitude;
  final double longitude;
  final Map<FuelType, double?> prices = {
    for (final ft in FuelType.values) ft: null,
  };

  _ItalyStation({
    this.owner,
    required this.brand,
    required this.address,
    required this.comune,
    required this.provincia,
    required this.latitude,
    required this.longitude,
  });
}
