/// API Service for fetching gas station data from the Ministry of Industry
library;

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../config/constants.dart';
import '../models/gas_station.dart';
import '../models/discount_plan.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Fetch all gas stations in Spain
  Future<List<GasStation>> fetchAllStations() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.allStations}'),
    );

    if (response.statusCode == 200) {
      return _parseStationsResponse(response.body);
    } else {
      throw Exception('Error al obtener estaciones: ${response.statusCode}');
    }
  }

  /// Fetch gas stations by province code (with retry logic)
  Future<List<GasStation>> fetchStationsByProvince(String provinceCode) async {
    int retries = 0;
    const maxRetries = 3;
    final baseDelay = const Duration(milliseconds: 500);

    while (retries < maxRetries) {
      try {
        final response = await http.get(
          Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.stationsByProvince}$provinceCode',
          ),
        );

        if (response.statusCode == 200) {
          return _parseStationsResponse(response.body);
        } else {
          throw Exception(
            'Error al obtener estaciones de la provincia: ${response.statusCode}',
          );
        }
      } catch (e) {
        retries++;
        if (retries >= maxRetries) {
          rethrow;
        }
        // Exponential backoff or progressive delay
        await Future.delayed(baseDelay * retries);
      }
    }

    throw Exception('Failed to fetch stations after $maxRetries retries');
  }

  /// Fetch list of provinces
  Future<List<Province>> fetchProvinces() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.provinces}'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Province.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener provincias: ${response.statusCode}');
    }
  }

  /// Fetch and parse discount plans from CSV
  Future<List<DiscountPlan>> fetchDiscountPlans() async {
    final httpClient = HttpClient()
      ..badCertificateCallback =
          ((X509Certificate cert, String host, int port) => true);
    final client = IOClient(httpClient);

    final response = await client.get(
      Uri.parse(
        'https://geoportalgasolineras.es/downloadReportPlanes?extension=CSV',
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
      if (c == 34) { // '"'
        inQuotes = !inQuotes;
      } else if (c == 44 && !inQuotes) { // ','
        result.add(_cleanCsvField(line.substring(start, i)));
        start = i + 1;
      }
    }
    result.add(_cleanCsvField(line.substring(start)));
    return result;
  }

  String _cleanCsvField(String s) {
    if (s.isEmpty) return s;
    bool startsQuote = s.codeUnitAt(0) == 34;
    bool endsQuote = s.codeUnitAt(s.length - 1) == 34;
    if (startsQuote && endsQuote && s.length >= 2) {
      s = s.substring(1, s.length - 1);
    }
    if (s.contains('"')) {
       return s.replaceAll('"', '');
    }
    return s;
  }

  /// Parse the JSON response and return list of GasStation
  List<GasStation> _parseStationsResponse(String responseBody) {
    final Map<String, dynamic> jsonData = json.decode(responseBody);

    if (jsonData['ResultadoConsulta'] != 'OK') {
      throw Exception('La consulta a la API falló');
    }

    final List<dynamic> stationsList = jsonData['ListaEESSPrecio'] ?? [];

    return stationsList
        .map((stationJson) => GasStation.fromJson(stationJson))
        .where((station) => station.latitude != 0 && station.longitude != 0)
        .toList();
  }
}

class Province {
  final String id;
  final String name;

  Province({required this.id, required this.name});

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      id: json['IDPovincia'] ?? '',
      name: json['Provincia'] ?? '',
    );
  }
}
