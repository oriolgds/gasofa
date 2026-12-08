/// Service to map coordinates to Spanish provinces and find nearby provinces
library;

import '../models/country.dart';

class ProvinceLookupService {
  static final ProvinceLookupService _instance =
      ProvinceLookupService._internal();
  factory ProvinceLookupService() => _instance;
  ProvinceLookupService._internal();

  /// Map of province codes to their approximate bounding boxes [minLat, maxLat, minLon, maxLon]
  static const Map<String, List<double>> _provinceBounds = {
    // Andalucía
    '04': [36.6, 37.6, -3.2, -1.6], // Almería
    '11': [36.0, 37.0, -6.4, -5.1], // Cádiz
    '14': [37.1, 38.7, -5.6, -4.0], // Córdoba
    '18': [36.7, 38.1, -4.3, -2.3], // Granada
    '21': [37.1, 38.3, -7.6, -6.2], // Huelva
    '23': [37.5, 38.6, -4.3, -2.4], // Jaén
    '29': [36.3, 37.1, -5.6, -3.7], // Málaga
    '41': [36.8, 38.2, -6.5, -4.6], // Sevilla
    // Aragón
    '22': [41.4, 42.9, -0.9, 0.8], // Huesca
    '44': [
      39.8,
      41.3,
      -2.3,
      0.4,
    ], // Teruel (Alcañiz & Eastern Teruel: -0.13 to 0.34)
    '50': [
      41.0,
      42.4,
      -2.1,
      0.4,
    ], // Zaragoza (Caspe & Eastern Zaragoza: -0.04 to 0.33)
    // Asturias
    '33': [42.8, 43.7, -7.2, -4.5], // Asturias
    // Baleares
    '07': [38.6, 40.1, 1.2, 4.4], // Baleares
    // Canarias
    '35': [27.5, 29.5, -18.3, -13.3], // Las Palmas
    '38': [27.5, 29.4, -18.3, -16.0], // Santa Cruz de Tenerife
    // Cantabria
    '39': [42.7, 43.6, -4.9, -3.1], // Cantabria
    // Castilla-La Mancha
    '02': [38.3, 39.7, -2.7, -1.0], // Albacete
    '13': [38.5, 39.9, -5.1, -2.8], // Ciudad Real
    '16': [39.3, 40.7, -3.2, -1.2], // Cuenca
    '19': [40.1, 41.4, -3.5, -1.5], // Guadalajara
    '45': [39.2, 40.4, -5.5, -3.1], // Toledo
    // Castilla y León
    '05': [40.0, 41.3, -5.7, -4.2], // Ávila
    '09': [41.6, 43.2, -4.3, -2.7], // Burgos
    '24': [42.0, 43.3, -7.1, -4.8], // León
    '34': [41.7, 43.1, -5.2, -3.7], // Palencia
    '37': [40.2, 41.4, -7.0, -5.3], // Salamanca
    '40': [40.8, 42.0, -4.6, -3.0], // Segovia
    '42': [41.1, 42.3, -3.5, -1.7], // Soria
    '47': [41.1, 42.3, -5.8, -4.3], // Valladolid
    '49': [41.1, 42.4, -7.1, -5.2], // Zamora
    // Cataluña
    '08': [41.2, 42.5, 1.0, 3.3], // Barcelona
    '17': [41.6, 42.5, 2.1, 3.4], // Girona
    '25': [41.3, 42.9, 0.3, 1.8], // Lleida
    '43': [40.5, 41.6, 0.2, 1.6], // Tarragona
    // Comunidad Valenciana
    '03': [37.8, 39.0, -1.0, 0.2], // Alicante
    '12': [39.6, 40.9, -0.8, 0.8], // Castellón
    '46': [38.7, 40.1, -1.5, 0.0], // Valencia
    // Extremadura
    '06': [37.9, 39.7, -7.6, -4.6], // Badajoz
    '10': [39.1, 40.5, -6.9, -5.0], // Cáceres
    // Galicia
    '15': [42.4, 43.8, -9.3, -7.7], // A Coruña
    '27': [42.2, 43.8, -7.9, -6.7], // Lugo
    '32': [41.8, 42.8, -8.5, -6.7], // Ourense
    '36': [41.9, 42.8, -9.0, -8.0], // Pontevedra
    // Madrid
    '28': [39.8, 41.2, -4.6, -3.1], // Madrid
    // Murcia
    '30': [37.3, 38.8, -2.4, -0.6], // Murcia
    // Navarra
    '31': [41.9, 43.3, -2.5, -0.7], // Navarra
    // País Vasco
    '01': [42.4, 43.2, -3.2, -2.2], // Álava
    '48': [43.0, 43.5, -3.4, -2.4], // Bizkaia
    '20': [42.9, 43.4, -2.6, -1.7], // Gipuzkoa
    // La Rioja
    '26': [41.9, 42.7, -3.2, -1.7], // La Rioja
    // Ceuta y Melilla
    '51': [35.8, 35.9, -5.4, -5.3], // Ceuta
    '52': [35.2, 35.3, -2.9, -2.9], // Melilla
  };

  /// Map of province codes to their neighboring provinces
  static const Map<String, List<String>> _provinceAdjacency = {
    '04': ['18', '29', '23'], // Almería
    '11': ['29', '41'], // Cádiz
    '14': ['41', '18', '23', '13'], // Córdoba
    '18': ['04', '29', '14', '23', '02'], // Granada
    '21': ['41', '06'], // Huelva
    '23': ['18', '14', '13', '02'], // Jaén
    '29': ['11', '41', '14', '18', '04'], // Málaga
    '41': ['21', '06', '10', '14', '29', '11'], // Sevilla
    '22': ['50', '31', '25'], // Huesca
    '44': ['50', '42', '16', '12', '43'], // Teruel
    '50': ['22', '31', '26', '42', '19', '40', '44'], // Zaragoza
    '33': ['27', '24', '39'], // Asturias
    '39': ['33', '24', '09', '01'], // Cantabria
    '02': ['13', '16', '12', '46', '30', '18', '23'], // Albacete
    '13': ['45', '10', '06', '14', '23', '02', '16'], // Ciudad Real
    '16': ['28', '19', '44', '12', '46', '02', '13', '45'], // Cuenca
    '19': ['28', '40', '42', '50', '44', '16'], // Guadalajara
    '45': ['28', '05', '10', '13', '16'], // Toledo
    '05': ['28', '40', '47', '37', '10', '45'], // Ávila
    '09': ['39', '34', '26', '42', '40'], // Burgos
    '24': ['33', '27', '32', '49', '47', '34'], // León
    '34': ['24', '39', '09', '47'], // Palencia
    '37': ['05', '47', '49', '10', '06'], // Salamanca
    '40': ['05', '28', '19', '42', '09', '47'], // Segovia
    '42': ['40', '19', '50', '26', '09'], // Soria
    '47': ['49', '37', '05', '40', '09', '34', '24'], // Valladolid
    '49': ['32', '27', '24', '47', '37'], // Zamora
    '08': ['17', '25', '43', '46'], // Barcelona
    '17': ['25', '08'], // Girona
    '25': ['22', '17', '08', '43'], // Lleida
    '43': ['25', '08', '46', '44'], // Tarragona
    '03': ['30', '02', '46'], // Alicante
    '12': ['44', '16', '46', '43'], // Castellón
    '46': ['12', '44', '16', '02', '03', '08', '43'], // Valencia
    '06': ['10', '13', '14', '41', '21', '37'], // Badajoz
    '10': ['05', '45', '13', '06', '37', '40'], // Cáceres
    '15': ['27', '36'], // A Coruña
    '27': ['15', '33', '24', '32', '36'], // Lugo
    '32': ['49', '24', '27', '36'], // Ourense
    '36': ['15', '27', '32'], // Pontevedra
    '28': ['40', '19', '16', '45', '05'], // Madrid
    '30': ['02', '03'], // Murcia
    '31': ['22', '50', '26', '20', '01'], // Navarra
    '01': ['39', '09', '26', '31', '48'], // Álava
    '48': ['20', '01'], // Bizkaia
    '20': ['31', '01', '48'], // Gipuzkoa
    '26': ['31', '50', '42', '09', '01'], // La Rioja
    '07': [], // Baleares (island)
    '35': [], // Las Palmas (island)
    '38': [], // Santa Cruz de Tenerife (island)
    '51': [], // Ceuta (enclave)
    '52': [], // Melilla (enclave)
  };

  /// Get province code from coordinates
  /// Returns null if coordinates don't match any province.
  /// When coordinates match multiple overlapping bounding boxes, returns the province
  /// whose bounding box center is closest to the given coordinates.
  String? getProvinceCodeFromCoordinates(double lat, double lon) {
    String? bestMatch;
    double minDistanceSq = double.infinity;

    for (final entry in _provinceBounds.entries) {
      final bounds = entry.value;
      final minLat = bounds[0];
      final maxLat = bounds[1];
      final minLon = bounds[2];
      final maxLon = bounds[3];

      if (lat >= minLat && lat <= maxLat && lon >= minLon && lon <= maxLon) {
        final centerLat = (minLat + maxLat) / 2.0;
        final centerLon = (minLon + maxLon) / 2.0;
        final distSq =
            (lat - centerLat) * (lat - centerLat) +
            (lon - centerLon) * (lon - centerLon);

        if (distSq < minDistanceSq) {
          minDistanceSq = distSq;
          bestMatch = entry.key;
        }
      }
    }

    if (bestMatch != null) return bestMatch;

    // Fallback: If point is outside all boxes, return closest box center
    for (final entry in _provinceBounds.entries) {
      final bounds = entry.value;
      final centerLat = (bounds[0] + bounds[1]) / 2.0;
      final centerLon = (bounds[2] + bounds[3]) / 2.0;
      final distSq =
          (lat - centerLat) * (lat - centerLat) +
          (lon - centerLon) * (lon - centerLon);

      if (distSq < minDistanceSq) {
        minDistanceSq = distSq;
        bestMatch = entry.key;
      }
    }
    return bestMatch;
  }

  /// Normalize a province name string by lowercasing, stripping accents, and removing non-alphanumeric chars.
  static String normalizeProvinceName(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[áàäâ]'), 'a')
        .replaceAll(RegExp(r'[éèëê]'), 'e')
        .replaceAll(RegExp(r'[íìïî]'), 'i')
        .replaceAll(RegExp(r'[óòöô]'), 'o')
        .replaceAll(RegExp(r'[úùüû]'), 'u')
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  /// Map of normalized province name/alias strings to their 2-digit province code.
  static final Map<String, String> _normalizedNameToCode = {
    '15': '15',
    'acoruna': '15',
    'coruna': '15',
    'corunaa': '15',
    '01': '01',
    'alava': '01',
    'araba': '01',
    'arabaalava': '01',
    '02': '02',
    'albacete': '02',
    '03': '03',
    'alicante': '03',
    'alacant': '03',
    'alicantealacant': '03',
    '04': '04',
    'almeria': '04',
    '33': '33',
    'asturias': '33',
    '05': '05',
    'avila': '05',
    '06': '06',
    'badajoz': '06',
    '08': '08',
    'barcelona': '08',
    '48': '48',
    'bizkaia': '48',
    'vizcaya': '48',
    '09': '09',
    'burgos': '09',
    '10': '10',
    'caceres': '10',
    '11': '11',
    'cadiz': '11',
    '39': '39',
    'cantabria': '39',
    '12': '12',
    'castellon': '12',
    'castello': '12',
    'castellocastellon': '12',
    '51': '51',
    'ceuta': '51',
    '13': '13',
    'ciudadreal': '13',
    '14': '14',
    'cordoba': '14',
    '16': '16',
    'cuenca': '16',
    '20': '20',
    'gipuzkoa': '20',
    'guipuzcoa': '20',
    '17': '17',
    'girona': '17',
    'gerona': '17',
    '18': '18',
    'granada': '18',
    '19': '19',
    'guadalajara': '19',
    '21': '21',
    'huelva': '21',
    '22': '22',
    'huesca': '22',
    '07': '07',
    'illesbalears': '07',
    'balears': '07',
    'baleares': '07',
    'illesbalearsbaleares': '07',
    '23': '23',
    'jaen': '23',
    '26': '26',
    'larioja': '26',
    'rioja': '26',
    '35': '35',
    'laspalmas': '35',
    '24': '24',
    'leon': '24',
    '25': '25',
    'lleida': '25',
    'lerida': '25',
    '27': '27',
    'lugo': '27',
    '28': '28',
    'madrid': '28',
    '29': '29',
    'malaga': '29',
    '52': '52',
    'melilla': '52',
    '30': '30',
    'murcia': '30',
    '31': '31',
    'navarra': '31',
    '32': '32',
    'ourense': '32',
    'orense': '32',
    '34': '34',
    'palencia': '34',
    '36': '36',
    'pontevedra': '36',
    '37': '37',
    'salamanca': '37',
    '38': '38',
    'santacruzdetenerife': '38',
    'tenerife': '38',
    '40': '40',
    'segovia': '40',
    '41': '41',
    'sevilla': '41',
    '42': '42',
    'soria': '42',
    '43': '43',
    'tarragona': '43',
    '44': '44',
    'teruel': '44',
    '45': '45',
    'toledo': '45',
    '46': '46',
    'valencia': '46',
    'valenciavalencia': '46',
    '47': '47',
    'valladolid': '47',
    '49': '49',
    'zamora': '49',
    '50': '50',
    'zaragoza': '50',
  };

  /// Get 2-digit province code from a province name string (returns null if unknown).
  String? getProvinceCodeFromName(String name) {
    if (name.trim().isEmpty) return null;
    final norm = normalizeProvinceName(name);
    if (_normalizedNameToCode.containsKey(norm)) {
      return _normalizedNameToCode[norm];
    }
    // Substring / fallback check
    for (final entry in _normalizedNameToCode.entries) {
      if (entry.key.length > 3 && norm.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Get list of neighboring province codes
  /// Returns empty list if province code not found
  List<String> getNearbyProvinceCodes(String provinceCode) {
    return _provinceAdjacency[provinceCode] ?? [];
  }

  /// Get all province codes except the specified ones
  /// Useful for getting remaining provinces to load in background
  /// Get list of province codes that intersect with the given bounds
  List<String> getProvincesInBounds(
    double minLat,
    double maxLat,
    double minLon,
    double maxLon,
  ) {
    final List<String> intersectingProvinces = [];

    for (final entry in _provinceBounds.entries) {
      final bounds = entry.value;
      final pMinLat = bounds[0];
      final pMaxLat = bounds[1];
      final pMinLon = bounds[2];
      final pMaxLon = bounds[3];

      // Check for intersection
      // A rectangle intersects another if they overlap on both axes
      bool latOverlap = (minLat <= pMaxLat) && (maxLat >= pMinLat);
      bool lonOverlap = (minLon <= pMaxLon) && (maxLon >= pMinLon);

      if (latOverlap && lonOverlap) {
        intersectingProvinces.add(entry.key);
      }
    }

    return intersectingProvinces;
  }

  /// Get Spanish border province codes located within [radiusKm] of [lat], [lng]
  /// when the user is in or near [neighboringCountry].
  List<String> getBorderProvincesWithinRadius(
    double lat,
    double lng,
    double radiusKm,
    Country neighboringCountry,
  ) {
    List<String> candidates;
    switch (neighboringCountry) {
      case Country.france:
        candidates = const ['20', '31', '22', '25', '17'];
      case Country.portugal:
        candidates = const ['36', '32', '49', '37', '10', '06', '21'];
      case Country.andorra:
        candidates = const ['25', '17'];
      default:
        candidates = const [
          '20',
          '31',
          '22',
          '25',
          '17',
          '36',
          '32',
          '49',
          '37',
          '10',
          '06',
          '21',
        ];
    }

    final List<String> matching = [];
    for (final code in candidates) {
      final bounds = _provinceBounds[code];
      if (bounds == null) continue;
      final minLat = bounds[0];
      final maxLat = bounds[1];
      final minLon = bounds[2];
      final maxLon = bounds[3];

      final clampedLat = lat.clamp(minLat, maxLat);
      final clampedLon = lng.clamp(minLon, maxLon);
      final dist = Country.haversineKm(lat, lng, clampedLat, clampedLon);
      if (dist <= radiusKm) {
        matching.add(code);
      }
    }
    return matching;
  }
}
