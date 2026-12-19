/// API service for fetching gas station data from Geoportal.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../models/discount_plan.dart';
import '../models/fuel_type.dart';

const Map<String, String> _geoportalHeaders = {
  'Accept': 'application/json, text/plain, */*',
  'Accept-Language': 'es-ES,es;q=0.9',
};

const Map<String, String> _geoportalPostHeaders = {
  ..._geoportalHeaders,
  'Content-Type': 'application/json; charset=UTF-8',
};

/// Geoportal product IDs for the fuel types supported by the app.
const Map<int, FuelType> geoportalProductFuelTypes = {
  1: FuelType.gasolina95,
  3: FuelType.gasolina98,
  4: FuelType.dieselA,
  5: FuelType.dieselPremium,
  6: FuelType.dieselB,
  7: FuelType.gasoilCalefaccio,
  17: FuelType.glp,
  18: FuelType.gnc,
};

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Fetch all gas stations in Spain.
  ///
  /// Geoportal returns one price per product search. Fetching the supported
  /// products in parallel avoids one request per station; the responses are
  /// merged by station ID in [_parseStationsResponse].
  Future<List<GasStation>> fetchAllStations() => _fetchStations();

  /// Fetch gas stations by province code (with retry logic).
  Future<List<GasStation>> fetchStationsByProvince(String provinceCode) =>
      _fetchStations(provinceCode: provinceCode);

  Future<List<GasStation>> _fetchStations({String? provinceCode}) async {
    int retries = 0;
    const maxRetries = 3;
    final baseDelay = const Duration(milliseconds: 500);

    while (retries < maxRetries) {
      try {
        final responses = await Future.wait(
          geoportalProductFuelTypes.keys.map(
            (productId) => _fetchProductStations(productId, provinceCode),
          ),
        );
        return await compute(_parseStationsResponse, {'responses': responses});
      } catch (e) {
        retries++;
        if (retries >= maxRetries) rethrow;
        await Future.delayed(baseDelay * retries);
      }
    }

    throw Exception('Failed to fetch stations after $maxRetries retries');
  }

  Future<Map<String, dynamic>> _fetchProductStations(
    int productId,
    String? provinceCode,
  ) async {
    final response = await http
        .post(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.stations}'),
          headers: _geoportalPostHeaders,
          body: jsonEncode(
            _buildSearchFilter(
              productId: productId,
              provinceCode: provinceCode,
            ),
          ),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener estaciones de Geoportal (producto $productId): ${response.statusCode}',
      );
    }

    return {'productId': productId, 'body': utf8.decode(response.bodyBytes)};
  }

  static Map<String, dynamic> _buildSearchFilter({
    required int productId,
    String? provinceCode,
  }) {
    return {
      'tipoEstacion': 'EESS',
      'idProvincia': provinceCode,
      'idMunicipio': '',
      'idProducto': productId.toString(),
      'rotulo': '',
      'eessEconomicas': false,
      'conPlanesDescuento': false,
      'horarioInicial': '',
      'horarioFinal': '',
      'calle': '',
      'numero': '',
      'codPostal': '',
      'tipoVenta': null,
      'tipoServicio': null,
      'idOperador': null,
      'nombrePlan': '',
      'idTipoDestinatario': null,
      'x0': '',
      'y0': '',
      'x1': '',
      'y1': '',
    };
  }

  /// Fetch list of provinces.
  Future<List<Province>> fetchProvinces() async {
    final response = await http
        .get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.provinces}'),
          headers: _geoportalHeaders,
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data =
          json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final provinces = data['provincias'] as List<dynamic>? ?? [];
      return provinces
          .whereType<Map<String, dynamic>>()
          .map(Province.fromJson)
          .toList();
    } else {
      throw Exception('Error al obtener provincias: ${response.statusCode}');
    }
  }

  /// Fetch and parse discount plans from CSV.
  Future<List<DiscountPlan>> fetchDiscountPlans() async {
    final response = await http.get(
      Uri.parse(
        'https://geoportalgasolineras.es/geoportal/downloadReportPlanes?extension=CSV',
      ),
    );

    if (response.statusCode == 200) {
      // Decode using Latin-1 to properly handle Spanish characters in this specific CSV
      final decodedBody = latin1.decode(response.bodyBytes);
      return _parseCsv(decodedBody);
    } else {
      throw Exception(
        'Error al obtener planes de descuento: ${response.statusCode}',
      );
    }
  }

  List<DiscountPlan> _parseCsv(String csvString) {
    final lines = csvString.split('\n');
    final plans = <DiscountPlan>[];

    // Skip header lines (usually 2 or 3 lines depending on the file format)
    // The actual data seems to start after "Operador,Nombre plan..."
    bool isDataLine = false;

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('Operador')) {
        isDataLine = true;
        continue;
      }

      if (!isDataLine) continue;

      // Simple CSV parsing handling quotes
      final row = _splitCsvLine(line);
      if (row.length >= 7) {
        try {
          plans.add(DiscountPlan.fromCsvRow(row));
        } catch (e) {
          // Skip malformed rows
        }
      }
    }

    return plans;
  }

  List<String> _splitCsvLine(String line) {
    // Fast path for lines without quotes
    if (!line.contains('"')) {
      return line.split(',');
    }

    final result = <String>[];
    bool inQuotes = false;
    int start = 0;

    // We can use codeUnits for faster iteration instead of char iteration
    final units = line.codeUnits;
    for (int i = 0; i < units.length; i++) {
      final c = units[i];
      if (c == 34) {
        // '"'
        inQuotes = !inQuotes;
      } else if (c == 44 && !inQuotes) {
        // ','
        result.add(_cleanCsvField(line.substring(start, i)));
        start = i + 1;
      }
    }
    result.add(_cleanCsvField(line.substring(start)));
    return result;
  }

  String _cleanCsvField(String s) {
    if (s.isEmpty) return s;
    if (s.contains('"')) {
      return s.replaceAll('"', '');
    }
    return s;
  }

  @visibleForTesting
  static List<GasStation> parseGeoportalResponses(
    List<Map<String, dynamic>> responses,
  ) => _parseStationsResponse({'responses': responses});

  /// Parse and merge product-specific Geoportal responses.
  ///
  /// Each response contains the station details plus one wrapper-level price.
  /// The returned stations contain the complete price map for all products.
  static List<GasStation> _parseStationsResponse(Map<String, dynamic> args) {
    final responses = args['responses'] as List<dynamic>? ?? [];
    final stationsById = <String, Map<String, dynamic>>{};
    final pricesById = <String, Map<FuelType, double?>>{};

    for (final response in responses) {
      if (response is! Map) continue;
      final productId = int.tryParse(response['productId']?.toString() ?? '');
      final fuelType = productId == null
          ? null
          : geoportalProductFuelTypes[productId];
      if (fuelType == null) continue;

      final data =
          json.decode(response['body'] as String) as Map<String, dynamic>;
      final stations = data['estaciones'];
      if (stations is! List) {
        throw Exception('Respuesta de Geoportal sin estaciones');
      }

      for (final entry in stations) {
        if (entry is! Map) continue;
        final station = entry['estacion'];
        if (station is! Map) continue;
        final stationJson = Map<String, dynamic>.from(station);
        final id = stationJson['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final existing = stationsById[id];
        if (existing == null) {
          stationsById[id] = stationJson;
        } else if (_isEmpty(existing['imagenEESS']) &&
            !_isEmpty(stationJson['imagenEESS'])) {
          existing['imagenEESS'] = stationJson['imagenEESS'];
        }

        final prices = pricesById.putIfAbsent(id, () => <FuelType, double?>{});
        prices[fuelType] = _parsePrice(entry['precio']);
      }
    }

    return stationsById.entries
        .map((entry) {
          final id = entry.key;
          final prices = {
            for (final fuelType in FuelType.values)
              fuelType: pricesById[id]?[fuelType],
          };
          return GasStation.fromGeoportalJson(entry.value, prices: prices);
        })
        .where((station) => station.latitude != 0 && station.longitude != 0)
        .toList();
  }

  static bool _isEmpty(dynamic value) =>
      value == null || value.toString().trim().isEmpty;

  static double? _parsePrice(dynamic value) {
    if (value == null) return null;
    final parsed = value is num
        ? value.toDouble()
        : double.tryParse(value.toString().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
    return parsed;
  }
}

class Province {
  final String id;
  final String name;

  Province({required this.id, required this.name});

  factory Province.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['IDPovincia'] ?? '').toString().padLeft(
      2,
      '0',
    );
    return Province(
      id: id,
      name:
          provincesCodes[id] ??
          json['nombre']?.toString() ??
          json['Provincia']?.toString() ??
          '',
    );
  }
}
