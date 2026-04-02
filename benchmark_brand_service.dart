import 'dart:core';

class BrandEntity {
  String brandId = '';
  String logoUrl = '';
  List<String> keywords = [];
}

class OptimizedBrandService {
  List<BrandEntity> _brands = [];
  final Map<String, String?> _logoCache = {};

  void setBrands(List<BrandEntity> brands) {
    _brands = brands;
    _logoCache.clear();
  }

  // Optimized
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

void main() {
  final brands = List.generate(50, (i) => BrandEntity()
    ..brandId = 'brand$i'
    ..logoUrl = 'url$i'
    ..keywords = List.generate(10, (j) => 'KEYWORD${i}_$j')
  );

  final optService = OptimizedBrandService()..setBrands(brands);

  final testNames = List.generate(1000, (i) => 'Some Station Name with keyword${i%50}_5 and other things');

  final sw2 = Stopwatch()..start();
  for (var i = 0; i < 100; i++) {
    for (final name in testNames) {
      optService.getLogoUrl(name);
    }
  }
  sw2.stop();

  print('Optimized (simulated real service logic): ${sw2.elapsedMilliseconds}ms');
}
