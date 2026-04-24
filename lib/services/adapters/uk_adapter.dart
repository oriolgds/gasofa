/// UK fuel price adapter using the public Fuel Finder CSV
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import 'fuel_api_adapter.dart';

class UkAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.uk;

  // Public CSV endpoint (updated twice daily, no auth required)
  // Direct CSV download URL from the Fuel Finder service
  static const _directCsvUrl =
      'https://assets.publishing.service.gov.uk/media/fuel-finder/fuel-prices.csv';

  @override
  Future<List<GasStation>> fetchAllStations() async {
    // Try the direct CSV URL first, fall back to the guidance page
    http.Response response;
    try {
      response = await http.get(Uri.parse(_directCsvUrl));
      if (response.statusCode != 200) {
        throw Exception('Status ${response.statusCode}');
      }
    } catch (_) {
      // Fallback: try alternative known URL patterns
      response = await http.get(Uri.parse(
        'https://www.gov.uk/fuel-finder/download',
      ));
      if (response.statusCode != 200) {
        throw Exception('UK Fuel Finder CSV error: ${response.statusCode}');
      }
    }

    final csv = utf8.decode(response.bodyBytes);
    final stations = _parseCsv(csv);

    if (kDebugMode) {
      debugPrint('UkAdapter: loaded ${stations.length} stations');
    }

    return stations;
  }

  List<GasStation> _parseCsv(String csv) {
    final lines = csv.split('\n');
    if (lines.length < 2) return [];

    // Parse header to find column indices dynamically
    final header = lines.first.toLowerCase().split(',');
    final colMap = <String, int>{};
    for (int i = 0; i < header.length; i++) {
      colMap[header[i].trim()] = i;
    }

    // Map of accumulated prices per station
    final Map<String, _UkStation> stationMap = {};

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final fields = _splitCsvLine(line);
      if (fields.length < 5) continue;

      // Try to identify fields from header
      final id = _field(fields, colMap, ['site_id', 'id', 'forecourt_id']) ?? '';
      if (id.isEmpty) continue;

      final station = stationMap.putIfAbsent(id, () => _UkStation(
        id: id,
        name: _field(fields, colMap, ['name', 'site_name', 'forecourt_name']) ?? '',
        brand: _field(fields, colMap, ['brand', 'operator']) ?? '',
        address: _field(fields, colMap, ['address', 'street']) ?? '',
        postcode: _field(fields, colMap, ['postcode', 'post_code', 'cp']) ?? '',
        latitude: _parseDouble(
            _field(fields, colMap, ['latitude', 'lat'])),
        longitude: _parseDouble(
            _field(fields, colMap, ['longitude', 'lng', 'lon'])),
      ));

      // Parse fuel price
      final fuelTypeStr =
          _field(fields, colMap, ['fuel_type', 'fuel', 'grade']) ?? '';
      final priceStr =
          _field(fields, colMap, ['price', 'price_pence_per_litre', 'pence_per_litre']) ?? '';

      final fuelType = _mapFuel(fuelTypeStr);
      if (fuelType == null) continue;

      final pricePence = double.tryParse(priceStr);
      if (pricePence == null || pricePence <= 0) continue;

      // Convert pence to pounds
      final pricePounds = pricePence / 100.0;

      final existing = station.prices[fuelType];
      if (existing == null || pricePounds < existing) {
        station.prices[fuelType] = pricePounds;
      }
    }

    return stationMap.values
        .where((s) => s.latitude != 0.0 && s.longitude != 0.0)
        .where((s) => s.prices.values.any((p) => p != null))
        .map((s) => GasStation(
              id: 'GB-${s.id}',
              name: s.name.isNotEmpty ? s.name : s.brand,
              address: s.address,
              postalCode: s.postcode,
              locality: '',
              municipality: '',
              province: s.postcode.length >= 2
                  ? s.postcode.substring(0, 2).toUpperCase()
                  : '',
              municipioId: '',
              latitude: s.latitude,
              longitude: s.longitude,
              schedule: '',
              prices: {
                for (final ft in FuelType.values)
                  ft: s.prices[ft],
              },
              country: Country.uk,
            ))
        .toList();
  }

  String? _field(
      List<String> fields, Map<String, int> colMap, List<String> keys) {
    for (final key in keys) {
      final idx = colMap[key];
      if (idx != null && idx < fields.length) {
        final val = fields[idx].trim();
        if (val.isNotEmpty) return val;
      }
    }
    return null;
  }

  List<String> _splitCsvLine(String line) {
    if (!line.contains('"')) return line.split(',');
    final result = <String>[];
    bool inQuotes = false;
    int start = 0;
    for (int i = 0; i < line.length; i++) {
      if (line.codeUnitAt(i) == 34) {
        inQuotes = !inQuotes;
      } else if (line.codeUnitAt(i) == 44 && !inQuotes) {
        result.add(line.substring(start, i).replaceAll('"', '').trim());
        start = i + 1;
      }
    }
    result.add(line.substring(start).replaceAll('"', '').trim());
    return result;
  }

  static FuelType? _mapFuel(String name) {
    final l = name.toLowerCase();
    if (l.contains('e10') || l.contains('unleaded')) return FuelType.gasolina95;
    if (l.contains('e5') || l.contains('super')) return FuelType.gasolina98;
    if (l.contains('b7') || l.contains('diesel')) return FuelType.dieselA;
    if (l.contains('lpg')) return FuelType.glp;
    return null;
  }

  static double _parseDouble(String? s) {
    if (s == null || s.isEmpty) return 0.0;
    return double.tryParse(s) ?? 0.0;
  }
}

class _UkStation {
  final String id;
  final String name;
  final String brand;
  final String address;
  final String postcode;
  final double latitude;
  final double longitude;
  final Map<FuelType, double?> prices = {};

  _UkStation({
    required this.id,
    required this.name,
    required this.brand,
    required this.address,
    required this.postcode,
    required this.latitude,
    required this.longitude,
  });
}
