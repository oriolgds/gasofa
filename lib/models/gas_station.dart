/// Gas station model with price and location data
library;

import 'fuel_type.dart';
import 'country.dart';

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
    required this.prices,
    this.country = Country.spain,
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
      country: Country.spain,
    );
  }

  static double _parseCoordinate(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite) return 0.0;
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
  String get brand {
    final n = name.toUpperCase();

    // International brands (all countries)
    if (n.contains('BP') || n.contains('B.P.')) return 'BP';
    if (n.contains('SHELL')) return 'Shell';
    if (n.contains('TOTAL') || n.contains('TOTALENERGIES')) return 'TotalEnergies';

    switch (country) {
      case Country.spain:
        if (n.contains('REPSOL')) return 'Repsol';
        if (n.contains('CEPSA')) return 'Cepsa';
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

      case Country.france:
        if (n.contains('LECLERC')) return 'Leclerc';
        if (n.contains('CARREFOUR MARKET')) return 'Carrefour Market';
        if (n.contains('CARREFOUR CONTACT')) return 'Carrefour Contact';
        if (n.contains('CARREFOUR')) return 'Carrefour';
        if (n.contains('INTERMARCHÉ') || n.contains('INTERMARCHE')) {
          return 'Intermarché';
        }
        if (n.contains('AUCHAN')) return 'Auchan';
        if (n.contains('ESSO')) return 'Esso';
        if (n.contains('AVIA')) return 'Avia';
        if (n.contains('SYSTÈME U') || n.contains('SYSTEME U') || n.contains('SUPER U') || n.contains('HYPER U') || n.contains('U EXPRESS')) {
          return 'Système U';
        }
        if (n.contains('NETTO')) return 'Netto';
        if (n.contains('ELAN')) return 'Elan';
        if (n.contains('MIGROS')) return 'MIGROS';
        if (n.contains('AGIP')) return 'Agip';

      case Country.portugal:
        if (n.contains('GALP')) return 'Galp';
        if (n.contains('REPSOL')) return 'Repsol';
        if (n.contains('CEPSA')) return 'Cepsa';
        if (n.contains('PRIO')) return 'Prio';

      case Country.italy:
        if (n.contains('ENI')) return 'ENI';
        if (n.contains('IP') || n == 'IP') return 'IP';
        if (n.contains('Q8')) return 'Q8';
        if (n.contains('TAMOIL')) return 'Tamoil';
        if (n.contains('ESSO')) return 'Esso';
        if (n.contains('AGIP')) return 'Agip';

      case Country.uk:
        if (n.contains('TESCO')) return 'Tesco';
        if (n.contains('SAINSBURY')) return 'Sainsbury\'s';
        if (n.contains('ASDA')) return 'Asda';
        if (n.contains('MORRISONS')) return 'Morrisons';
        if (n.contains('ESSO')) return 'Esso';
        if (n.contains('JET')) return 'Jet';
    }
    return 'Otros';
  }
}
