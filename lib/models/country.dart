/// Country enum representing supported European countries
library;

import 'dart:math' as math;

enum Country {
  spain(
    code: 'ES',
    flag: '🇪🇸',
    displayNameKey: 'country_spain',
    currencySymbol: '€',
    priceUnit: '€/L',
    centerLat: 40.4168,
    centerLng: -3.7038,
    defaultZoom: 6.0,
    // Bounding box [minLat, maxLat, minLng, maxLng]
    minLat: 27.6,
    maxLat: 43.8,
    minLng: -18.2,
    maxLng: 4.4,
  ),
  portugal(
    code: 'PT',
    flag: '🇵🇹',
    displayNameKey: 'country_portugal',
    currencySymbol: '€',
    priceUnit: '€/L',
    centerLat: 39.3999,
    centerLng: -8.2245,
    defaultZoom: 7.0,
    minLat: 36.9,
    maxLat: 42.2,
    minLng: -9.5,
    maxLng: -6.2,
  ),
  france(
    code: 'FR',
    flag: '🇫🇷',
    displayNameKey: 'country_france',
    currencySymbol: '€',
    priceUnit: '€/L',
    centerLat: 46.2276,
    centerLng: 2.2137,
    defaultZoom: 6.0,
    minLat: 41.3,
    maxLat: 51.1,
    minLng: -5.2,
    maxLng: 9.6,
  ),
  uk(
    code: 'GB',
    flag: '🇬🇧',
    displayNameKey: 'country_uk',
    currencySymbol: '£',
    priceUnit: '£/L',
    centerLat: 54.0,
    centerLng: -2.0,
    defaultZoom: 6.0,
    minLat: 49.9,
    maxLat: 60.9,
    minLng: -8.6,
    maxLng: 1.8,
  ),
  italy(
    code: 'IT',
    flag: '🇮🇹',
    displayNameKey: 'country_italy',
    currencySymbol: '€',
    priceUnit: '€/L',
    centerLat: 41.8719,
    centerLng: 12.5674,
    defaultZoom: 6.0,
    minLat: 35.5,
    maxLat: 47.1,
    minLng: 6.6,
    maxLng: 18.5,
  ),
  andorra(
    code: 'AD',
    flag: '🇦🇩',
    displayNameKey: 'country_andorra',
    currencySymbol: '€',
    priceUnit: '€/L',
    centerLat: 42.5063,
    centerLng: 1.5218,
    defaultZoom: 11.0,
    minLat: 42.42,
    maxLat: 42.66,
    minLng: 1.41,
    maxLng: 1.79,
  );

  final String code;
  final String flag;
  final String displayNameKey;
  final String currencySymbol;
  final String priceUnit;
  final double centerLat;
  final double centerLng;
  final double defaultZoom;
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  const Country({
    required this.code,
    required this.flag,
    required this.displayNameKey,
    required this.currencySymbol,
    required this.priceUnit,
    required this.centerLat,
    required this.centerLng,
    required this.defaultZoom,
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });

  /// Check if coordinates fall within this country's bounding box
  bool containsPoint(double lat, double lng) {
    return lat >= minLat && lat <= maxLat && lng >= minLng && lng <= maxLng;
  }

  /// Check if a bounding box intersects with this country's bounding box
  bool intersectsBounds(double south, double north, double west, double east) {
    return minLng <= east &&
        maxLng >= west &&
        minLat <= north &&
        maxLat >= south;
  }

  /// Whether this country uses progressive regional loading
  bool get usesRegionalLoading => this == Country.spain;

  /// Neighboring countries that share a direct land border
  List<Country> get landNeighbors {
    switch (this) {
      case Country.spain:
        return [Country.andorra, Country.portugal, Country.france];
      case Country.portugal:
        return [Country.spain];
      case Country.france:
        return [Country.andorra, Country.spain, Country.italy];
      case Country.andorra:
        return [Country.spain, Country.france];
      case Country.italy:
        return [Country.france];
      case Country.uk:
        return [];
    }
  }

  /// Minimum approximate distance in km from a point to this country's bounding box.
  /// Returns 0.0 if the point is within the country's bounding box.
  double distanceToBoundingBoxKm(double lat, double lng) {
    if (containsPoint(lat, lng)) return 0.0;
    final clampedLat = lat.clamp(minLat, maxLat);
    final clampedLng = lng.clamp(minLng, maxLng);
    return haversineKm(lat, lng, clampedLat, clampedLng);
  }

  /// Haversine distance in km between two lat/lng points
  static double haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * (math.pi / 180.0);
    final dLng = (lng2 - lng1) * (math.pi / 180.0);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180.0)) *
            math.cos(lat2 * (math.pi / 180.0)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  /// Find a country by its ISO code
  static Country? fromCode(String code) {
    final upper = code.toUpperCase();
    for (final c in Country.values) {
      if (c.code == upper) return c;
    }
    return null;
  }

  /// Detect country from GPS coordinates.
  ///
  /// Finds all countries whose bounding box contains the point, then picks
  /// the one whose geographic center is closest (great-circle distance proxy).
  /// This disambiguates border regions where multiple bboxes overlap, e.g.
  /// Barcelona sits inside both Spain's and France's rectangles — but Spain's
  /// center is much closer.
  static Country? fromCoordinates(double lat, double lng) {
    Country? best;
    double bestDist = double.infinity;

    for (final country in Country.values) {
      if (!country.containsPoint(lat, lng)) continue;
      final dist = _centerDistanceSq(
        lat,
        lng,
        country.centerLat,
        country.centerLng,
      );
      if (dist < bestDist) {
        bestDist = dist;
        best = country;
      }
    }
    return best;
  }

  /// Squared approximate great-circle distance to a center point.
  /// Uses a simple equirectangular projection — fast enough for country selection.
  static double _centerDistanceSq(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const deg2rad = 3.14159265358979 / 180.0;
    final dLat = (lat1 - lat2) * deg2rad;
    final avgLat = (lat1 + lat2) / 2 * deg2rad;
    final cosLat = avgLat < 1.5708
        ? (1.0 - avgLat * avgLat / 2)
        : 0.0; // fast cos approx
    final dLng = (lng1 - lng2) * deg2rad * cosLat;
    return dLat * dLat + dLng * dLng;
  }

  /// Format a price according to the country's convention
  String formatPrice(double? price) {
    if (price == null) return '-';
    return '${price.toStringAsFixed(3)} $priceUnit';
  }
}
