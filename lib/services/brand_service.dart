/// Service that fetches brand logo metadata and resolves logo URLs for gas stations
library;

import 'dart:convert';
import 'package:http/http.dart' as http;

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

  /// Load brand definitions from the remote manifest. Safe to call multiple times.
  Future<void> loadBrands() async {
    if (_loaded) return;
    try {
      final response = await http.get(Uri.parse(_manifestUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        _baseUrl = (data['base_url'] as String?) ?? '';
        final logosList = data['logos'] as List<dynamic>;
        _brands = logosList
            .map((e) => _BrandEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _loaded = true;
      }
    } catch (_) {
      // silently fail — no logos if offline
    }
  }

  /// Returns the full logo URL for a given station name, or null if unknown.
  String? getLogoUrl(String stationName) {
    if (!_loaded || _brands.isEmpty) return null;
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
