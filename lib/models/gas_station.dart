/// Gas station model with price and location data
library;

import 'fuel_type.dart';

class GasStation {
  final String id;
  final String name;
  final String address;
  final String postalCode;
  final String locality;
  final String municipality;
  final String province;

  /// Numeric municipality identifier from the Ministry API (`IDMunicipio`).
  /// Used to query the historical price endpoint which filters by municipality.
  final String municipioId;

  final double latitude;
  final double longitude;
  final String schedule;
  final Map<FuelType, double?> prices;
  double? distanceKm;

  // Pre-computed fields for performance optimization during filtering
  late final bool isCooperative = name.toUpperCase().contains('COOP');
  late final bool isOpen24H = schedule.toUpperCase().contains('24H');
  late final String searchName = name.toLowerCase();
  late final String brand = _computeBrand();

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
    required this.prices,
    this.distanceKm,
  });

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
    );
  }

  static double _parseCoordinate(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null || parsed.isNaN) return 0.0;
    return parsed;
  }

  static Map<FuelType, double?> _parsePrices(Map<String, dynamic> json) {
    return {
      for (var fuelType in FuelType.values)
        fuelType: _parsePrice(json[fuelType.apiField]),
    };
  }

  static double? _parsePrice(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value.replaceAll(',', '.'));
  }

  /// Get price for a specific fuel type
  double? getPrice(FuelType fuelType) => prices[fuelType];

  /// Check if station has price for a specific fuel type
  bool hasPrice(FuelType fuelType) => prices[fuelType] != null;

  /// Get formatted price string
  String getPriceFormatted(FuelType fuelType) {
    final price = prices[fuelType];
    if (price == null) return '-';
    return '${price.toStringAsFixed(3)} €/L';
  }

  /// Get formatted distance string
  String get distanceFormatted {
    if (distanceKm == null) return '-';
    if (distanceKm! < 1) {
      return '${(distanceKm! * 1000).round()} m';
    }
    return '${distanceKm!.toStringAsFixed(1)} km';
  }

  /// Compute simplified brand name for filtering
  String _computeBrand() {
    final n = name.toUpperCase();
    if (n.contains('REPSOL')) return 'Repsol';
    if (n.contains('CEPSA')) return 'Cepsa';
    if (n.contains('BP') || n.contains('B.P.')) return 'BP';
    if (n.contains('SHELL')) return 'Shell';
    if (n.contains('GALP')) return 'Galp';
    if (n.contains('PLENOIL')) return 'Plenoil';
    if (n.contains('BALLENOIL')) return 'Ballenoil';
    if (n.contains('PETROPRIX')) return 'Petroprix';
    if (n.contains('PETRONOR')) return 'Petronor';
    if (n.contains('CARREFOUR')) return 'Carrefour';
    if (n.contains('ALCAMPO')) return 'Alcampo';
    if (n.contains('EROSKI')) return 'Eroski';
    if (n.contains('BONAREA') ||
        n.contains('BONÀREA') ||
        n.contains('BON AREA') ||
        n.contains('BON ÀREA')) {
      return 'BonÀrea';
    }
    return 'Otros';
  }
}
