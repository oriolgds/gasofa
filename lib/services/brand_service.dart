/// Service that fetches brand logo metadata and resolves logo URLs for gas stations.
/// On first run, fetches from network and persists strongly-typed BrandEntity to Isar.
/// On subsequent runs, loads instantly from Isar structure and refreshes silently.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/brand_entity.dart';
import '../models/fast_hash.dart';
import 'database_service.dart';

class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;
  BrandService._internal();

  static const _manifestUrl = 'https://gasofas.pages.dev/v2/images/brands.json';

  List<BrandEntity> _brands = [];
  bool _loaded = false;
  final Map<String, String?> _logoCache = {};
  final Map<String, String?> _brandIdCache = {};

  RegExp? _brandRegex;
  final Map<String, BrandEntity> _keywordToBrand = {};

  final _db = DatabaseService();

  void _buildSearchIndex() {
    _keywordToBrand.clear();
    final allKeywords = <String>[];

    for (final brand in _brands) {
      for (final keyword in brand.keywords) {
        final upperKeyword = keyword.toUpperCase();
        _keywordToBrand[upperKeyword] = brand;
        allKeywords.add(upperKeyword);
      }
    }

    if (allKeywords.isNotEmpty) {
      allKeywords.sort((a, b) => b.length.compareTo(a.length));
      final alternation = allKeywords.map(RegExp.escape).join('|');
      _brandRegex = RegExp(
        '(?:^|[^\\p{L}\\p{N}])(?<kw>$alternation)(?=[^\\p{L}\\p{N}]|\$)',
        caseSensitive: false,
        unicode: true,
      );
    } else {
      _brandRegex = null;
    }
  }

  /// Check if a brand is available in the given country.
  /// Andorra ('AD') accepts brands available in Spain ('ES') or France ('FR'),
  /// as importers in Andorra source fuel through Spanish and French distributors.
  bool _isBrandAvailableInCountry(BrandEntity brand, String countryCode) {
    if (brand.countries.isEmpty) return true;
    final upperCode = countryCode.toUpperCase();
    if (brand.countries.contains(upperCode)) return true;
    if (upperCode == 'AD') {
      return brand.countries.contains('ES') || brand.countries.contains('FR');
    }
    return false;
  }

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
        _buildSearchIndex();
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
          final countries = List<String>.from(map['country'] as List? ?? []);

          return BrandEntity()
            ..id = fastHash(id)
            ..brandId = id
            ..logoUrl = '$baseUrl$file'
            ..keywords = keywords
            ..countries = countries;
        }).toList();

        // Update RAM and Isar
        _brands = parsedBrands;
        _logoCache.clear();
        _brandIdCache.clear();
        _buildSearchIndex();
        await _db.saveBrands(parsedBrands);
        _loaded = true;
      }
    } catch (_) {
      // Stick with cache if network fails
    }
  }

  /// Returns the full logo URL for a given station name, or null if unknown.
  /// If [countryCode] is provided, only returns the URL if the brand is available in that country.
  String? getLogoUrl(String stationName, {String? countryCode}) {
    if (_brands.isEmpty) return null;

    final normalizedCountryCode = countryCode?.toUpperCase();
    final cacheKey = normalizedCountryCode != null
        ? '$normalizedCountryCode:$stationName'
        : stationName;
    if (_logoCache.containsKey(cacheKey)) {
      return _logoCache[cacheKey];
    }

    if (_brandRegex != null) {
      final match = _brandRegex!.firstMatch(stationName);
      if (match != null) {
        final matchedKeyword = match.namedGroup('kw')!.toUpperCase();
        final brand = _keywordToBrand[matchedKeyword];
        if (brand != null) {
          if (countryCode != null &&
              !_isBrandAvailableInCountry(brand, countryCode)) {
            _logoCache[cacheKey] = null;
            return null;
          }

          final logoUrl = brand.logoUrl;
          _logoCache[cacheKey] = logoUrl;
          return logoUrl;
        }
      }
    }

    // Cache the miss
    _logoCache[cacheKey] = null;
    return null;
  }

  /// Returns the canonical brand ID for a given station name, or null if unknown.
  String? getBrandId(String stationName, {String? countryCode}) {
    if (_brands.isEmpty) return null;

    final normalizedCountryCode = countryCode?.toUpperCase();
    final cacheKey = normalizedCountryCode != null
        ? '$normalizedCountryCode:$stationName'
        : stationName;
    if (_brandIdCache.containsKey(cacheKey)) {
      return _brandIdCache[cacheKey];
    }

    if (_brandRegex != null) {
      final match = _brandRegex!.firstMatch(stationName);
      if (match != null) {
        final matchedKeyword = match.namedGroup('kw')!.toUpperCase();
        final brand = _keywordToBrand[matchedKeyword];
        if (brand != null) {
          if (countryCode != null &&
              !_isBrandAvailableInCountry(brand, countryCode)) {
            _brandIdCache[cacheKey] = null;
            return null;
          }
          final brandId = brand.brandId;
          _brandIdCache[cacheKey] = brandId;
          return brandId;
        }
      }
    }

    _brandIdCache[cacheKey] = null;
    return null;
  }

  /// Formats a lowercase brandId into a display-friendly string
  static String formatBrandName(String id) {
    if (id.isEmpty) return id;
    if (id.toLowerCase() == 'bp') return 'BP';
    if (id.toLowerCase() == 'q8') return 'Q8';
    if (id.toLowerCase() == 'eni') return 'ENI';
    if (id.toLowerCase() == 'ip') return 'IP';
    if (id.toLowerCase() == 'cepsa') return 'Cepsa';
    if (id.toLowerCase() == 'repsol') return 'Repsol';
    if (id.toLowerCase() == 'galp') return 'Galp';
    if (id.toLowerCase() == 'shell') return 'Shell';
    if (id.toLowerCase() == 'total' || id.toLowerCase() == 'totalenergies') {
      return 'TotalEnergies';
    }
    if (id.toLowerCase() == 'bonarea') return 'BonÀrea';

    return id[0].toUpperCase() + id.substring(1).toLowerCase();
  }

  /// Returns a list of all brand IDs available in a specific country.
  List<String> getBrandsForCountry(String countryCode) {
    return _brands
        .where((b) => _isBrandAvailableInCountry(b, countryCode))
        .map((b) => b.brandId)
        .toList();
  }

  /// Returns all loaded brands.
  List<BrandEntity> getAllBrands() => _brands;
}
