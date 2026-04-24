/// France fuel price adapter using data.economie.gouv.fr open data API
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import 'fuel_api_adapter.dart';

class FranceAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.france;

  static const _baseUrl =
      'https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/'
      'prix-des-carburants-en-france-flux-instantane-v2';

  @override
  Future<List<GasStation>> fetchAllStations() async {
    // Use paginated records endpoint for reliability
    final List<GasStation> allStations = [];
    int offset = 0;
    const limit = 100;
    bool hasMore = true;

    while (hasMore) {
      final uri = Uri.parse(
        '$_baseUrl/records?limit=$limit&offset=$offset'
        '&select=id,adresse,ville,cp,latitude,longitude,'
        'sp95_prix,sp95_maj,sp98_prix,gazole_prix,e10_prix,e85_prix,gplc_prix,'
        'horaires_automate_24_24',
      );

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'France API error: ${response.statusCode}',
        );
      }

      final data = json.decode(response.body);
      final results = data['results'] as List<dynamic>? ?? [];

      if (results.isEmpty) {
        hasMore = false;
        break;
      }

      for (final record in results) {
        final station = _parseStation(record);
        if (station != null) allStations.add(station);
      }

      offset += limit;
      // data.economie.gouv.fr returns total_count
      final totalCount = data['total_count'] as int? ?? 0;
      if (offset >= totalCount) hasMore = false;
    }

    if (kDebugMode) {
      debugPrint('FranceAdapter: loaded ${allStations.length} stations');
    }

    return allStations;
  }

  GasStation? _parseStation(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    if (id.isEmpty) return null;

    double lat = _parseDouble(json['latitude']) ?? 0.0;
    double lng = _parseDouble(json['longitude']) ?? 0.0;
    if (lat > 90.0 || lat < -90.0) lat /= 100000.0;
    if (lng > 180.0 || lng < -180.0) lng /= 100000.0;
    if (lat == 0.0 || lng == 0.0) return null;

    final prices = <FuelType, double?>{
      FuelType.gasolina95: _parseDouble(json['e10_prix']),
      FuelType.gasolina98: _parseDouble(json['sp98_prix']),
      FuelType.dieselA: _parseDouble(json['gazole_prix']),
      FuelType.dieselB: null,
      FuelType.dieselPremium: null,
      FuelType.glp: _parseDouble(json['gplc_prix']),
      FuelType.gnc: null,
    };

    // Use SP95 as fallback if E10 not available
    if (prices[FuelType.gasolina95] == null) {
      prices[FuelType.gasolina95] = _parseDouble(json['sp95_prix']);
    }

    final ville = json['ville']?.toString() ?? '';
    final cp = json['cp']?.toString() ?? '';
    final adresse = json['adresse']?.toString() ?? '';

    // Extract département from postal code (first 2 digits)
    final dept = cp.length >= 2 ? cp.substring(0, 2) : '';

    final is24h = json['horaires_automate_24_24']?.toString() == 'Oui';

    return GasStation(
      id: 'FR-$id',
      name: ville.isNotEmpty ? ville : 'Station',
      address: adresse,
      postalCode: cp,
      locality: ville,
      municipality: ville,
      province: dept,
      municipioId: '',
      latitude: lat,
      longitude: lng,
      schedule: is24h ? '24H' : '',
      prices: prices,
      country: Country.france,
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) {
      final d = value.toDouble();
      return d == 0.0 ? null : d;
    }
    final s = value.toString().replaceAll(',', '.');
    final d = double.tryParse(s);
    return (d == null || d == 0.0) ? null : d;
  }
}
