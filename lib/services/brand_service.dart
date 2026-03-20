/// Service that fetches brand logo metadata and resolves logo URLs for gas stations.
/// On first run, fetches from network and persists to Isar.
/// On subsequent runs, loads instantly from Isar and refreshes in the background.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_service.dart';

class _BrandEntry {
  final String id;
  final String file;
  final List<String> keywords;

  _BrandEntry({required this.id, required this.file, required this.keywords});

  factory _BrandEntry.fromJson(Map<String, dynamic> json) {
    return _BrandEntry(
      id: json['id'] as String,
      file: json['file'] as String,
      keywords: List<String>.from(json['keywords'] as List),
    );
  }
}

class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;
  BrandService._internal();

  static const _manifestUrl = 'https://gasofas.pages.dev/v1/brands.json';

  List<_BrandEntry> _brands = [];
  String _baseUrl = '';
  bool _loaded = false;

  final _db = DatabaseService();

  /// Load brand definitions.
  /// 1. Restore instantly from Isar cache (if available).
  /// 2. Then fetch fresh data from network and update Isar in background.
  Future<void> loadBrands() async {
    if (_loaded) return;

    // ── Step 1: Load from Isar cache immediately ──────────────────────────────
    try {
      final cached = await _db.getBrandCacheJson();
      if (cached != null) {
        _parseBrandsJson(cached);
      }
    } catch (_) {
      // Ignore cache read errors
    }

    // ── Step 2: Fetch fresh data from network (fire-and-forget) ───────────────
    _refreshFromNetwork();
  }

  /// Fetch the manifest from the network, update in-memory data and Isar cache.
  Future<void> _refreshFromNetwork() async {
    try {
      final response = await http.get(Uri.parse(_manifestUrl));
      if (response.statusCode == 200) {
        _parseBrandsJson(response.body);
        await _db.saveBrandCacheJson(response.body);
        _loaded = true;
      }
    } catch (_) {
      // Stay with whatever was loaded from cache
    }
  }

  /// Parse a raw JSON string into in-memory brand data.
  void _parseBrandsJson(String rawJson) {
    try {
      final data = json.decode(rawJson) as Map<String, dynamic>;
      _baseUrl = (data['base_url'] as String?) ?? '';
      final logosList = data['logos'] as List<dynamic>;
      _brands = logosList
          .map((e) => _BrandEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      _loaded = true;
    } catch (_) {
      // Malformed JSON — skip
    }
  }

  /// Returns the full logo URL for a given station name, or null if unknown.
  String? getLogoUrl(String stationName) {
    if (_brands.isEmpty) return null;
    final upper = stationName.toUpperCase();
    for (final brand in _brands) {
      for (final keyword in brand.keywords) {
        if (upper.contains(keyword)) {
          return '$_baseUrl${brand.file}';
        }
      }
    }
    return null;
  }
}
