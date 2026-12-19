/// Brand matching backed by the metadata bundled with the app.
///
/// Station logos are deliberately not stored here; they come from Geoportal's
/// station responses and are exposed by [GasStation.logoUrl].
library;

import '../models/brand_catalog.dart';
import '../models/brand_entity.dart';
import '../models/fast_hash.dart';

class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;

  BrandService._internal() {
    _brands = brandCatalog
        .map(
          (definition) => BrandEntity()
            ..id = fastHash(definition.id)
            ..brandId = definition.id
            ..keywords = List<String>.from(definition.keywords)
            ..countries = List<String>.from(definition.countries),
        )
        .toList();
    _buildSearchIndex();
  }

  List<BrandEntity> _brands = [];
  final Map<String, String?> _brandIdCache = {};

  RegExp? _brandRegex;
  final Map<String, BrandEntity> _keywordToBrand = {};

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
