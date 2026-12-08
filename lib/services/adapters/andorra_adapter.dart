/// Andorra fuel price adapter using Govern d'Andorra ArcGIS FeatureServer REST API
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import '../database_service.dart';
import 'fuel_api_adapter.dart';

class AndorraAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.andorra;

  /// Official Government of Andorra FeatureServer endpoint (Layer 1 = Current Prices)
  static const _queryUrl =
      'https://sig.govern.ad/server/rest/services/CARBURANTS/CARBURANTS/FeatureServer/1/query';

  static const _headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
    'Accept': 'application/json, text/plain, */*',
    'Accept-Language': 'ca,es;q=0.9,en;q=0.8',
  };

  @override
  Future<List<GasStation>> fetchAllStations() async {
    try {
      final uri = Uri.parse(_queryUrl).replace(
        queryParameters: {
          'where': '1=1',
          'outFields':
              'idIPE,NOM,Marca_importador,Parroquia,idProducte,Tipus_carburant,PREU,DataInici',
          'outSR': '4326',
          'f': 'json',
        },
      );

      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Andorra API HTTP error: ${response.statusCode}');
      }

      final data =
          json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final stations = parseFeatureServerJson(data);

      if (kDebugMode) {
        debugPrint(
          'AndorraAdapter: loaded ${stations.length} stations from Govern d\'Andorra API',
        );
      }

      return stations;
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('AndorraAdapter: Error fetching from network: $e\n$stack');
      }

      // Resilient fallback: return cached stations from local Isar database
      try {
        final cached = await DatabaseService().getStationsByCountry('AD');
        if (cached.isNotEmpty) {
          if (kDebugMode) {
            debugPrint(
              'AndorraAdapter: loaded ${cached.length} stations from local cache fallback',
            );
          }
          return cached.map((e) => e.toGasStation()).toList();
        }
      } catch (cacheErr) {
        if (kDebugMode) {
          debugPrint(
            'AndorraAdapter: Error reading from cache fallback: $cacheErr',
          );
        }
      }

      rethrow;
    }
  }

  /// Parse the ArcGIS FeatureServer response JSON into a list of [GasStation]s.
  /// Exposed statically for easy testing with mock JSON responses.
  static List<GasStation> parseFeatureServerJson(Map<String, dynamic> json) {
    final features = json['features'] as List<dynamic>? ?? [];
    if (features.isEmpty) return [];

    // Map station ID (idIPE) -> station builder
    final Map<int, _StationAccumulator> stationsMap = {};

    for (final feat in features) {
      if (feat is! Map<String, dynamic>) continue;
      final attrs = feat['attributes'] as Map<String, dynamic>?;
      if (attrs == null) continue;

      final idIpeRaw = attrs['idIPE'];
      if (idIpeRaw == null) continue;
      final idIPE = idIpeRaw is int
          ? idIpeRaw
          : int.tryParse(idIpeRaw.toString());
      if (idIPE == null) continue;

      // Centroid coordinates from polygon geometry rings
      double? lat;
      double? lng;
      final geom = feat['geometry'] as Map<String, dynamic>?;
      if (geom != null) {
        final rings = geom['rings'] as List<dynamic>?;
        if (rings != null && rings.isNotEmpty) {
          final firstRing = rings.first as List<dynamic>?;
          if (firstRing != null && firstRing.isNotEmpty) {
            double sumLat = 0.0;
            double sumLng = 0.0;
            int count = 0;
            for (final point in firstRing) {
              if (point is List && point.length >= 2) {
                final pLng = (point[0] as num?)?.toDouble();
                final pLat = (point[1] as num?)?.toDouble();
                if (pLat != null && pLng != null) {
                  sumLat += pLat;
                  sumLng += pLng;
                  count++;
                }
              }
            }
            if (count > 0) {
              lat = sumLat / count;
              lng = sumLng / count;
            }
          }
        }
      }

      final rawName = attrs['NOM']?.toString().trim() ?? 'Estació $idIPE';
      final brand = attrs['Marca_importador']?.toString().trim() ?? '';
      final name =
          (brand.isNotEmpty &&
              !rawName.toUpperCase().contains(brand.toUpperCase()))
          ? '$brand $rawName'
          : rawName;
      final parroquia = attrs['Parroquia']?.toString().trim() ?? '';
      final idProducte = (attrs['idProducte'] as num?)?.toInt();
      final preu = _parseDouble(attrs['PREU']);

      final acc = stationsMap.putIfAbsent(
        idIPE,
        () => _StationAccumulator(
          idIPE: idIPE,
          name: name,
          brand: brand,
          parroquia: parroquia,
          lat: lat,
          lng: lng,
        ),
      );

      // Keep latest/best coordinates if not present earlier
      if (acc.lat == null && lat != null) acc.lat = lat;
      if (acc.lng == null && lng != null) acc.lng = lng;
      if (acc.brand.isEmpty && brand.isNotEmpty) acc.brand = brand;

      if (idProducte != null && preu != null) {
        final fuelType = mapProductIdToFuelType(idProducte);
        if (fuelType != null) {
          // If already set for gasoilCalefaccio, prefer product 7 (domicili) over 10 (botiga)
          if (fuelType == FuelType.gasoilCalefaccio &&
              acc.prices.containsKey(fuelType) &&
              idProducte == 10) {
            // Keep existing product 7 price
          } else {
            acc.prices[fuelType] = preu;
          }
        }
      }
    }

    final result = <GasStation>[];
    for (final acc in stationsMap.values) {
      final station = acc.toGasStation();
      if (station != null) {
        result.add(station);
      }
    }

    return result;
  }

  /// Maps Govern d'Andorra official fuel product IDs to [FuelType].
  ///
  /// Official product IDs:
  /// - 4: Gasolina sense plom 95 octans
  /// - 5: Gasolina sense plom 98 octans
  /// - 6: Gasoil de locomoció
  /// - 7: Gasoil de calefacció domicili
  /// - 8: Gasoil de locomoció millorat (Premium)
  /// - 10: Gasoil calefacció botiga
  /// - 11: GLP
  static FuelType? mapProductIdToFuelType(int idProducte) {
    switch (idProducte) {
      case 4:
        return FuelType.gasolina95;
      case 5:
        return FuelType.gasolina98;
      case 6:
        return FuelType.dieselA;
      case 8:
        return FuelType.dieselPremium;
      case 7:
      case 10:
        return FuelType.gasoilCalefaccio;
      case 11:
        return FuelType.glp;
      default:
        return null;
    }
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) {
      final d = value.toDouble();
      return (d == 0.0 || !d.isFinite) ? null : d;
    }
    final s = value.toString().replaceAll(',', '.');
    final d = double.tryParse(s);
    return (d == null || d == 0.0 || !d.isFinite) ? null : d;
  }
}

class _StationAccumulator {
  final int idIPE;
  final String name;
  String brand;
  final String parroquia;
  double? lat;
  double? lng;
  final Map<FuelType, double?> prices = {};

  _StationAccumulator({
    required this.idIPE,
    required this.name,
    required this.brand,
    required this.parroquia,
    this.lat,
    this.lng,
  });

  GasStation? toGasStation() {
    // Fill all FuelType keys so that GasStation.prices has complete mapping
    final fullPrices = <FuelType, double?>{
      for (final ft in FuelType.values) ft: prices[ft],
    };

    final stationLat = lat ?? 0.0;
    final stationLng = lng ?? 0.0;

    // Use parish as locality, municipality, and province
    final locality = parroquia.isNotEmpty ? parroquia : 'Andorra';

    return GasStation(
      id: 'AD-$idIPE',
      name: name,
      address: parroquia.isNotEmpty ? '$name, $parroquia' : name,
      postalCode: '',
      locality: locality,
      municipality: locality,
      province: locality,
      municipioId: '',
      latitude: stationLat,
      longitude: stationLng,
      schedule: '',
      prices: fullPrices,
      country: Country.andorra,
    );
  }
}
