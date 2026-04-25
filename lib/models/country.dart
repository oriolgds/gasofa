/// Country enum representing supported European countries
library;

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

  /// Whether this country uses province-by-province loading (Spain)
  /// vs bulk loading (all others)
  bool get usesRegionalLoading => this == Country.spain;

  /// Find a country by its ISO code
  static Country? fromCode(String code) {
    final upper = code.toUpperCase();
    for (final c in Country.values) {
      if (c.code == upper) return c;
    }
    return null;
  }

  /// Detect country from GPS coordinates.
  /// Non-Spain countries are checked first because Spain's bounding box
  /// is very large (covers Atlantic islands) and would incorrectly match
  /// coordinates that belong to Portugal, France, or the UK.
  static Country? fromCoordinates(double lat, double lng) {
    // Check specific (smaller) countries first to avoid Spain's large
    // bounding box swallowing their coordinates.
    const priority = [
      Country.portugal,
      Country.uk,
      Country.france,
      Country.italy,
      Country.spain, // checked last — largest / most overlapping bbox
    ];
    for (final country in priority) {
      if (country.containsPoint(lat, lng)) {
        return country;
      }
    }
    return null;
  }

  /// Format a price according to the country's convention
  String formatPrice(double? price) {
    if (price == null) return '-';
    return '${price.toStringAsFixed(3)} $priceUnit';
  }
}
