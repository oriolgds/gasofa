/// Italy fuel price adapter using MIMIT open data CSVs
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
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

  Future<String> _fetchCsv(String url, Map<String, String> headers) async {
    int attempts = 0;
    while (attempts < 3) {
      final httpClient = HttpClient()
        ..connectionTimeout = const Duration(seconds: 30)
        ..idleTimeout = const Duration(seconds: 30);
      try {
        final request = await httpClient.getUrl(Uri.parse(url));
        headers.forEach((key, value) {
          request.headers.set(key, value);
        });

        final response = await request.close().timeout(
          const Duration(seconds: 60),
        );

        if (response.statusCode != 200) {
          throw Exception('HTTP Error: ${response.statusCode}');
        }

        final bytes = <int>[];
        await for (var chunk in response) {
          bytes.addAll(chunk);
        }
        return utf8.decode(bytes);
      } catch (e) {
        attempts++;
        if (kDebugMode) {
          debugPrint('ItalyAdapter: Attempt $attempts failed for $url - $e');
        }
        if (attempts >= 3) {
          rethrow;
        }
        await Future.delayed(Duration(seconds: 2 * attempts));
      } finally {
        httpClient.close();
      }
    }
    throw Exception('Failed after 3 attempts');
  }

  @override
  Future<List<GasStation>> fetchAllStations() async {
    final headers = {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
      'Accept':
          'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
      'Accept-Language': 'it-IT,it;q=0.9,en-US;q=0.8,en;q=0.7',
      'Accept-Encoding':
          'identity', // Disable gzip/deflate: prevents mid-stream decompression errors
      'Connection': 'close',
    };

    final anagraficaCsv = await _fetchCsv(_anagraficaUrl, headers);
    // Wait between requests: MIMIT server drops connections on rapid sequential hits
    await Future.delayed(const Duration(seconds: 3));
    final prezziCsv = await _fetchCsv(_prezziUrl, headers);

    final stations = await compute(_parseWorker, {
      'anagraficaCsv': anagraficaCsv,
      'prezziCsv': prezziCsv,
    });

    if (kDebugMode) {
      debugPrint('ItalyAdapter: loaded ${stations.length} stations');
    }
    return stations;
  }

  static List<GasStation> _parseWorker(Map<String, String> data) {
    final anagraficaCsv = data['anagraficaCsv']!;
    final prezziCsv = data['prezziCsv']!;

    final stationMap = _parseAnagrafica(anagraficaCsv);
    _parsePrezzi(prezziCsv, stationMap);

    final stations = <GasStation>[];
    for (final entry in stationMap.entries) {
      final info = entry.value;
      if (info.latitude == 0.0 || info.longitude == 0.0) continue;
      if (info.prices.values.every((p) => p == null)) continue;

      stations.add(
        GasStation(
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
        ),
      );
    }
    return stations;
  }

  static Map<String, _ItalyStation> _parseAnagrafica(String csv) {
    final map = <String, _ItalyStation>{};
    if (csv.isEmpty) return map;

    int start = 0;
    int end = csv.indexOf('\n');
    if (end == -1) return map;

    String firstLine = csv.substring(start, end);
    final delimiter = firstLine.contains('|') ? '|' : ';';

    start = end + 1;
    while (start < csv.length) {
      end = csv.indexOf('\n', start);
      if (end == -1) end = csv.length;

      if (end > start) {
        final line = csv.substring(start, end).trim();
        if (line.isNotEmpty) {
          final f = line.split(delimiter);
          if (f.length >= 10) {
            final id = f[0].trim();
            if (id.isNotEmpty) {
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
          }
        }
      }
      start = end + 1;
    }
    return map;
  }

  static void _parsePrezzi(String csv, Map<String, _ItalyStation> stationMap) {
    if (csv.isEmpty) return;

    int start = 0;
    int end = csv.indexOf('\n');
    if (end == -1) return;

    String firstLine = csv.substring(start, end);
    final delimiter = firstLine.contains('|') ? '|' : ';';

    start = end + 1;
    while (start < csv.length) {
      end = csv.indexOf('\n', start);
      if (end == -1) end = csv.length;

      if (end > start) {
        final line = csv.substring(start, end).trim();
        if (line.isNotEmpty) {
          final f = line.split(delimiter);
          if (f.length >= 4) {
            final id = f[0].trim();
            final station = stationMap[id];
            if (station != null) {
              final fuelType = _mapFuel(f[1].trim());
              if (fuelType != null) {
                final price = double.tryParse(f[2].trim().replaceAll(',', '.'));
                if (price != null && price > 0) {
                  final isSelf = f[3].trim() == '1';
                  final existing = station.prices[fuelType];
                  if (existing == null || (isSelf && price < existing)) {
                    station.prices[fuelType] = price;
                  }
                }
              }
            }
          }
        }
      }
      start = end + 1;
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
