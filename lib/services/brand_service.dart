/// Service that fetches brand logo metadata and resolves logo URLs for gas stations.
/// On first run, fetches from network and persists strongly-typed BrandEntity to Isar.
/// On subsequent runs, loads instantly from Isar structure and refreshes silently.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/brand_entity.dart';
import 'database_service.dart';

class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;
  BrandService._internal();

  static const _manifestUrl = 'https://gasofas.pages.dev/v1/brands.json';

  List<BrandEntity> _brands = [];
  final Map<String, String?> _logoCache = {};
  bool _loaded = false;

  final _db = DatabaseService();

  /// Load brand definitions.
  /// 1. Restore instantly from Isar table.
  /// 2. Refresh from network exactly like Station items.
  Future<void> loadBrands() async {
    if (_loaded) return;

    // ── Step 1: Load structured rows from Isar instantly ──────────────────────
    try {
      final cachedBrands = await _db.getAllBrands();
      if (cachedBrands.isNotEmpty) {
        _brands = cachedBrands;
        _logoCache.clear();
        _loaded = true;
      }
    } catch (_) {
      // Ignore cache failures
    }

    // ── Step 2: Fetch fresh data from network in background ───────────────────
    _refreshFromNetwork();
  }

  /// Fetch the manifest, parse the base_url+path manually, and save rows to Isar
  Future<void> _refreshFromNetwork() async {
    try {
      final response = await http.get(Uri.parse(_manifestUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final baseUrl = (data['base_url'] as String?) ?? '';
        final logosList = data['logos'] as List<dynamic>;

        final parsedBrands = logosList.map((e) {
          final map = e as Map<String, dynamic>;
          final id = map['id'] as String;
          final file = map['file'] as String;
          final keywords = List<String>.from(map['keywords'] as List);

          return BrandEntity()
            ..brandId = id
            ..logoUrl = '$baseUrl$file'
            ..keywords = keywords;
        }).toList();

        // Update RAM and Isar
        _brands = parsedBrands;
        _logoCache.clear();
        await _db.saveBrands(parsedBrands);
        _loaded = true;
      }
    } catch (_) {
      // Stick with cache if network fails
    }
  }

  /// Returns the full logo URL for a given station name, or null if unknown.
  String? getLogoUrl(String stationName) {
    if (_brands.isEmpty) return null;
    if (_logoCache.containsKey(stationName)) return _logoCache[stationName];

    final upper = stationName.toUpperCase();
    for (final brand in _brands) {
      for (final keyword in brand.keywords) {
        if (upper.contains(keyword)) {
          final result = brand.logoUrl;
          _logoCache[stationName] = result;
          return result;
        }
      }
    }

    _logoCache[stationName] = null;
    return null;
  }
}
