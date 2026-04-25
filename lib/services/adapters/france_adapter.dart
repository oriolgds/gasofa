/// France fuel price adapter using data.economie.gouv.fr open data API
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import '../../models/french_name_entity.dart';
import '../database_service.dart';
import 'fuel_api_adapter.dart';

class FranceAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.france;

  static const _baseUrl =
      'https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/'
      'prix-des-carburants-en-france-flux-instantane-v2';

  @override
  Future<List<GasStation>> fetchAllStations() async {
    // 1. Ensure French names are cached
    final dbService = DatabaseService();
    final lastUpdated = await dbService.getFrenchNamesLastUpdated();
    
    // Refresh cache if older than 1 week or empty
    if (lastUpdated == null || DateTime.now().difference(lastUpdated).inDays >= 7) {
      try {
        final namesResponse = await http.get(Uri.parse('https://gasofas.pages.dev/v1/names_fr.json'));
        if (namesResponse.statusCode == 200) {
          final data = json.decode(namesResponse.body) as Map<String, dynamic>;
          final entities = <FrenchNameEntity>[];
          data.forEach((id, info) {
            if (info is Map<String, dynamic>) {
              entities.add(
                FrenchNameEntity()
                  ..stationId = id
                  ..name = info['name']?.toString() ?? ''
                  ..brand = info['brand']?.toString() ?? '',
              );
            }
          });
          await dbService.saveFrenchNames(entities);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to fetch French names: $e');
      }
    }

    final namesMap = await dbService.getFrenchNames();

    // 2. Use paginated records endpoint for reliability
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
        final station = _parseStation(record, namesMap);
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

  GasStation? _parseStation(Map<String, dynamic> json, Map<String, FrenchNameEntity> namesMap) {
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

    // Apply mapped brand if available, otherwise fallback to ville
    final mappedData = namesMap[id];
    final title = mappedData != null && mappedData.brand.isNotEmpty 
        ? mappedData.brand 
        : (ville.isNotEmpty ? ville : 'Station');

    return GasStation(
      id: 'FR-$id',
      name: title,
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
