/// UK fuel price adapter using the public Fuel Finder CSV
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import '../../models/country.dart';
import '../../models/fuel_type.dart';
import '../../models/gas_station.dart';
import 'fuel_api_adapter.dart';

class UkAdapter implements FuelApiAdapter {
  @override
  Country get country => Country.uk;

  // Static list of Open Data JSON URLs for UK fuel prices
  static const _ukRetailerUrls = [
    'https://fuelprices.asconagroup.co.uk/newfuel.json',
    'https://storelocator.asda.com/fuel_prices_data.json',
    'https://www.bp.com/en_gb/united-kingdom/home/fuelprices/fuel_prices_data.json',
    'https://fuelprices.esso.co.uk/latestdata.json',
    'https://jetlocal.co.uk/fuel_prices_data.json',
    'https://devapi.krlpos.com/integration/live_price/krl',
    'https://www.morrisons.com/fuel-prices/fuel.json',
    'https://fuel.motorfuelgroup.com/fuel_prices_data.json',
    'https://www.rontec-servicestations.co.uk/fuel-prices/data/fuel_prices_data.json',
    'https://api.sainsburys.co.uk/v1/exports/latest/fuel_prices_data.json',
    'https://www.sgnretail.uk/files/data/SGN_daily_fuel_prices.json',
    'https://www.shell.co.uk/fuel-prices-data.html',
    'https://www.tesco.com/fuel_prices/fuel_prices_data.json',
  ];

  @override
  Future<List<GasStation>> fetchAllStations() async {
    final headers = {
      'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
      'Accept':
          'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
      'Accept-Language': 'en-GB,en-US;q=0.9,en;q=0.8',
      'Connection': 'keep-alive',
    };

    final ioClient = HttpClient()
      ..badCertificateCallback =
          ((X509Certificate cert, String host, int port) => true);
    final client = IOClient(ioClient);

    final futures = _ukRetailerUrls.map((url) async {
      try {
        final response = await client
            .get(Uri.parse(url), headers: headers)
            .timeout(const Duration(seconds: 30));
        if (response.statusCode == 200) {
          return utf8.decode(response.bodyBytes);
        } else {
          if (kDebugMode) {
            debugPrint(
              'UkAdapter: Error fetching $url - Status ${response.statusCode}',
            );
          }
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('UkAdapter: Exception fetching $url - $e');
        }
      }
      return null;
    });

    final results = await Future.wait(futures);
    client.close();

    final stations = await compute(_parseAllJson, results);

    if (kDebugMode) {
      debugPrint('UkAdapter: loaded ${stations.length} stations');
    }

    return stations;
  }

  static List<GasStation> _parseAllJson(List<String?> results) {
    final stations = <GasStation>[];
    for (final jsonStr in results) {
      if (jsonStr == null || jsonStr.isEmpty) continue;
      try {
        stations.addAll(_parseJson(jsonStr));
      } catch (e) {
        if (kDebugMode) {
          debugPrint('UkAdapter: Exception parsing JSON - $e');
        }
      }
    }
    return stations;
  }

  static List<GasStation> _parseJson(String jsonStr) {
    // some endpoints might return HTML/garbage if failing, check if it starts with {
    if (!jsonStr.trimLeft().startsWith('{')) return [];

    final data = json.decode(jsonStr) as Map<String, dynamic>;
    final stationsData = data['stations'] as List<dynamic>? ?? [];

    return stationsData
        .map((s) {
          try {
            final loc = s['location'] as Map<String, dynamic>?;
            if (loc == null) return null;

            final lat = _parseDouble(loc['latitude'] ?? loc['lat']);
            final lng = _parseDouble(
              loc['longitude'] ?? loc['lng'] ?? loc['lon'],
            );
            if (lat == 0.0 || lng == 0.0) return null;

            final pricesData = s['prices'] as Map<String, dynamic>?;
            if (pricesData == null) return null;

            final prices = <FuelType, double>{};
            pricesData.forEach((key, value) {
              final pricePence = _parseDouble(value);
              if (pricePence > 0) {
                final ft = _mapFuel(key);
                if (ft != null) {
                  prices[ft] = pricePence / 100.0;
                }
              }
            });

            if (prices.isEmpty) return null;

            final id = s['site_id']?.toString() ?? '';
            if (id.isEmpty) return null;

            final brand = s['brand']?.toString() ?? '';
            final address = s['address']?.toString() ?? '';
            final postcode = s['postcode']?.toString() ?? '';

            return GasStation(
              id: 'GB-$id',
              name: brand,
              address: address,
              postalCode: postcode,
              locality: '',
              municipality: '',
              province: postcode.length >= 2
                  ? postcode.substring(0, 2).toUpperCase()
                  : '',
              municipioId: '',
              latitude: lat,
              longitude: lng,
              schedule: '',
              prices: {for (final ft in FuelType.values) ft: prices[ft]},
              country: Country.uk,
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<GasStation>()
        .toList();
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static FuelType? _mapFuel(String name) {
    final l = name.toUpperCase();
    if (l == 'E10') return FuelType.gasolina95;
    if (l == 'E5') return FuelType.gasolina98;
    if (l == 'B7') return FuelType.dieselA;
    if (l == 'SDV') return FuelType.dieselPremium;
    if (l == 'LPG') return FuelType.glp;
    return null;
  }
}
