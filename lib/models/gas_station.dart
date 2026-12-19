/// Gas station model with price and location data
library;

import 'fuel_type.dart';
import 'country.dart';
import '../config/constants.dart';
import '../services/brand_service.dart';
import '../services/province_lookup_service.dart';

class GasStation {
  final String id;
  final String name;
  final String address;
  final String postalCode;
  final String locality;
  final String municipality;
  final String province;

  /// Optional numeric municipality identifier retained for historical-price integrations.
  final String municipioId;

  final double latitude;
  final double longitude;
  final String schedule;
  final String? logoUrl;
  final Map<FuelType, double?> prices;
  final Map<FuelType, double?> officialPrices;
  final Country country;
  double? distanceKm;

  // Pre-computed fields for performance optimization during filtering
  late final bool isCooperative = name.toUpperCase().contains('COOP');
  late final bool isOpen24H = schedule.toUpperCase().contains('24H');
  late final String searchName = name.toLowerCase();

  GasStation({
    required this.id,
    required this.name,
    required this.address,
    required this.postalCode,
    required this.locality,
    required this.municipality,
    required this.province,
    required this.municipioId,
    required this.latitude,
    required this.longitude,
    required this.schedule,
    this.logoUrl,
    required this.prices,
    Map<FuelType, double?>? officialPrices,
    this.country = Country.spain,
    this.distanceKm,
  }) : officialPrices = officialPrices ?? Map<FuelType, double?>.from(prices);

  factory GasStation.fromJson(Map<String, dynamic> json) {
    return GasStation(
      id: json['IDEESS'] ?? '',
      name: json['Rótulo'] ?? 'Desconocido',
      address: json['Dirección'] ?? '',
      postalCode: json['C.P.'] ?? '',
      locality: json['Localidad'] ?? '',
      municipality: json['Municipio'] ?? '',
      province: json['Provincia'] ?? '',
      municipioId: json['IDMunicipio']?.toString() ?? '',
      latitude: _parseCoordinate(json['Latitud']),
      longitude: _parseCoordinate(json['Longitud (WGS84)']),
      schedule: json['Horario'] ?? '',
      prices: _parsePrices(json),
      country: Country.spain,
    );
  }

  /// Builds a station from the station object returned by Geoportal searches.
  /// Prices are merged by [ApiService] from the product-specific responses.
  factory GasStation.fromGeoportalJson(
    Map<String, dynamic> json, {
    Map<FuelType, double?>? prices,
    String? logoUrl,
  }) {
    return GasStation(
      id: json['id']?.toString() ?? '',
      name: _stringValue(json['rotulo'], fallback: 'Desconocido'),
      address: _stringValue(json['direccion']),
      postalCode: _stringValue(json['codPostal']),
      locality: _stringValue(json['localidad']),
      municipality: _stringValue(json['municipio']),
      province: _parseProvince(json['provincia']),
      municipioId: _stringValue(json['idMunicipio'] ?? json['municipioId']),
      latitude: _parseCoordinate(json['coordenadaY_dec']),
      longitude: _parseCoordinate(json['coordenadaX_dec']),
      schedule: _stringValue(json['horario']),
      logoUrl: logoUrl ?? _logoUrlFromPath(json['imagenEESS']),
      prices:
          prices ?? {for (final fuelType in FuelType.values) fuelType: null},
      country: Country.spain,
    );
  }

  static String _stringValue(dynamic value, {String fallback = ''}) {
    final result = value?.toString().trim() ?? '';
    return result.isEmpty ? fallback : result;
  }

  static String _parseProvince(dynamic value) {
    final name = _stringValue(value);
    if (name.isEmpty) return name;
    final code = ProvinceLookupService().getProvinceCodeFromName(name);
    return code != null ? provincesCodes[code] ?? name : name;
  }

  static String? _logoUrlFromPath(dynamic value) {
    final path = _stringValue(value);
    if (path.isEmpty || path.startsWith('data:')) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.replaceAll('\\', '/');
    return '${ApiConstants.logoBaseUrl}${normalized.startsWith('/') ? normalized.substring(1) : normalized}';
  }

  static double _parseCoordinate(dynamic value) {
    if (value == null) return 0.0;
    final parsed = value is num
        ? value.toDouble()
        : double.tryParse(value.toString().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite) return 0.0;
    return parsed;
  }

  static Map<FuelType, double?> _parsePrices(Map<String, dynamic> json) {
    return {
      for (var fuelType in FuelType.values)
        fuelType: _parsePrice(json[fuelType.apiField]),
    };
  }

  static double? _parsePrice(dynamic value) {
    if (value == null) return null;
    final parsed = value is num
        ? value.toDouble()
        : double.tryParse(value.toString().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
    return parsed;
  }

  /// Get price for a specific fuel type
  double? getPrice(FuelType fuelType) => prices[fuelType];

  /// Get official price for a specific fuel type (unaffected by community overrides)
  double? getOfficialPrice(FuelType fuelType) =>
      officialPrices[fuelType] ?? prices[fuelType];

  /// Check if station has price for a specific fuel type
  bool hasPrice(FuelType fuelType) => prices[fuelType] != null;

  /// Get formatted price string using the country's currency
  String getPriceFormatted(FuelType fuelType) {
    final price = prices[fuelType];
    if (price == null) return '-';
    return '${price.toStringAsFixed(3)} ${country.priceUnit}';
  }

  /// Get formatted distance string
  String get distanceFormatted {
    if (distanceKm == null) return '-';
    if (distanceKm! < 1) {
      return '${(distanceKm! * 1000).round()} m';
    }
    return '${distanceKm!.toStringAsFixed(1)} km';
  }

  /// Get simplified brand name for filtering
  late final String brand = () {
    final brandId = BrandService().getBrandId(name, countryCode: country.code);
    if (brandId != null) {
      return BrandService.formatBrandName(brandId);
    }
    return 'Otros';
  }();
}
