/// Portugal fuel price adapter using DGEG API (no auth required)
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import 'fuel_api_adapter.dart';

class PortugalAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.portugal;

  static const _baseUrl =
      'https://precoscombustiveis.dgeg.gov.pt/api/PrecoComb/PesquisarPostos';

  @override
  Future<List<GasStation>> fetchAllStations() async {
    // Fetch all stations with large page size, no fuel type filter
    final Map<String, List<_PriceRecord>> stationPrices = {};
    final Map<String, Map<String, dynamic>> stationInfo = {};

    int page = 1;
    bool hasMore = true;

    while (hasMore) {
      final uri = Uri.parse(
        '$_baseUrl?idsTiposComb=&idMarca=&idTipoPosto='
        '&idDistrito=&idsMunicipios=&qtdPorPagina=500&pagina=$page',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Portugal DGEG API error: ${response.statusCode}');
      }

      final data = json.decode(response.body);

      // The API returns a result object with 'resultado' array
      final List<dynamic> results =
          data['resultado'] ?? data['Resultado'] ?? [];

      if (results.isEmpty) {
        // Try alternative response shape — sometimes it's a flat list
        if (data is List) {
          for (final item in data) {
            _processRecord(item, stationPrices, stationInfo);
          }
          hasMore = false;
          break;
        }
        hasMore = false;
        break;
      }

      for (final record in results) {
        _processRecord(record, stationPrices, stationInfo);
      }

      // Check pagination
      final pageSize = 500;

      if (results.length < pageSize) {
        hasMore = false;
      } else {
        page++;
      }
    }

    final stations = await compute(_parseWorker, {'prices': stationPrices, 'info': stationInfo});

    if (kDebugMode) {
      debugPrint('PortugalAdapter: loaded ${stations.length} stations');
    }

    return stations;
  }

  static List<GasStation> _parseWorker(Map<String, dynamic> args) {
    final stationPrices = args['prices'] as Map<String, List<_PriceRecord>>;
    final stationInfo = args['info'] as Map<String, Map<String, dynamic>>;

    // Build GasStation objects by grouping prices per station
    final List<GasStation> stations = [];
    for (final entry in stationInfo.entries) {
      final id = entry.key;
      final info = entry.value;
      final prices = stationPrices[id] ?? [];

      final priceMap = <FuelType, double?>{
        for (final ft in FuelType.values) ft: null,
      };

      for (final p in prices) {
        final fuelType = _mapFuelType(p.fuelName);
        if (fuelType != null && p.price > 0) {
          // Keep the lowest price if multiple entries for same fuel type
          final existing = priceMap[fuelType];
          if (existing == null || p.price < existing) {
            priceMap[fuelType] = p.price;
          }
        }
      }

      final lat = _parseDouble(info['Latitude'] ?? info['latitude']);
      final lng = _parseDouble(info['Longitude'] ?? info['longitude']);
      if (lat == null || lng == null || lat == 0.0 || lng == 0.0) continue;

      stations.add(GasStation(
        id: 'PT-$id',
        name: (info['NomePosto'] ?? info['Marca'] ?? 'Posto').toString(),
        address: (info['Morada'] ?? info['morada'] ?? '').toString(),
        postalCode: (info['CodPostal'] ?? info['codPostal'] ?? '').toString(),
        locality: (info['Localidade'] ?? info['localidade'] ?? '').toString(),
        municipality:
            (info['Municipio'] ?? info['municipio'] ?? '').toString(),
        province: (info['Distrito'] ?? info['distrito'] ?? '').toString(),
        municipioId: '',
        latitude: lat,
        longitude: lng,
        schedule: (info['Horario'] ?? info['horario'] ?? '').toString(),
        prices: priceMap,
        country: Country.portugal,
      ));
    }

    return stations;
  }

  static void _processRecord(
    Map<String, dynamic> record,
    Map<String, List<_PriceRecord>> stationPrices,
    Map<String, Map<String, dynamic>> stationInfo,
  ) {
    // Station ID — try multiple field name variants
    final id = (record['Id'] ??
            record['id'] ??
            record['IdPosto'] ??
            record['IDEESS'] ??
            '')
        .toString();
    if (id.isEmpty) return;

    stationInfo.putIfAbsent(id, () => record);

    final fuelName = (record['TipoCombustivel'] ??
            record['Combustivel'] ??
            record['tipoCombustivel'] ??
            '')
        .toString();
    final priceRaw =
        record['Preco'] ?? record['preco'] ?? record['PrecoMedio'];

    final price = _parseDouble(priceRaw);
    if (fuelName.isNotEmpty && price != null && price > 0) {
      stationPrices.putIfAbsent(id, () => []);
      stationPrices[id]!.add(_PriceRecord(fuelName, price));
    }
  }

  static FuelType? _mapFuelType(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('95') || lower.contains('gasolina simples')) {
      return FuelType.gasolina95;
    }
    if (lower.contains('98')) {
      return FuelType.gasolina98;
    }
    if (lower.contains('gasóleo') ||
        lower.contains('gasoleo') ||
        lower.contains('diesel')) {
      if (lower.contains('colorido') || lower.contains('agrícola')) {
        return FuelType.dieselB;
      }
      return FuelType.dieselA;
    }
    if (lower.contains('gpl')) {
      return FuelType.glp;
    }
    if (lower.contains('gnc') || lower.contains('gás natural')) {
      return FuelType.gnc;
    }
    return null;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    String s = value.toString().replaceAll('€', '').trim();
    s = s.replaceAll(',', '.');
    return double.tryParse(s);
  }
}

class _PriceRecord {
  final String fuelName;
  final double price;
  _PriceRecord(this.fuelName, this.price);
}
