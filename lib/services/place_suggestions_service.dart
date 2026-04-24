/// Service that fetches city/place autocomplete suggestions via the
/// free Nominatim (OpenStreetMap) API — no API key required.
library;

import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceSuggestion {
  final String displayName; // Short label shown in the dropdown
  final String fullName; // Full address for context (secondary line)
  final double lat;
  final double lng;

  const PlaceSuggestion({
    required this.displayName,
    required this.fullName,
    required this.lat,
    required this.lng,
  });
}

class PlaceSuggestionsService {
  static final PlaceSuggestionsService _instance =
      PlaceSuggestionsService._internal();
  factory PlaceSuggestionsService() => _instance;
  PlaceSuggestionsService._internal();

  static const String _baseUrl = 'https://nominatim.openstreetmap.org/search';

  static double _parseCoordinate(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    final parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null || parsed.isNaN) return 0.0;
    return parsed;
  }

  /// Return up to [limit] place suggestions for [query] in Spain.
  Future<List<PlaceSuggestion>> getSuggestions(
    String query, {
    int limit = 5,
  }) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'countrycodes': 'es',
          'limit': '$limit',
          'addressdetails': '1',
          'featuretype': 'city',
          'dedupe': '1',
        },
      );

      final response = await http
          .get(
            uri,
            headers: {
              // Nominatim requires a descriptive User-Agent
              'User-Agent': 'Gasofa/1.0 (gasofa.es)',
            },
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) return [];

      final List<dynamic> data = json.decode(response.body);

      return data
          .map((item) {
            final address = item['address'] as Map<String, dynamic>? ?? {};

            // Build a short, human-readable display name
            final city =
                address['city'] as String? ??
                address['town'] as String? ??
                address['village'] as String? ??
                address['municipality'] as String? ??
                address['county'] as String? ??
                item['name'] as String? ??
                '';

            final province =
                address['state'] as String? ??
                address['province'] as String? ??
                '';

            final displayName = [
              city,
              province,
            ].where((s) => s.isNotEmpty).join(', ');

            // Full name as secondary text
            final fullName = (item['display_name'] as String?) ?? displayName;

            return PlaceSuggestion(
              displayName: displayName.isNotEmpty ? displayName : fullName,
              fullName: fullName,
              lat: _parseCoordinate(item['lat'] as String?),
              lng: _parseCoordinate(item['lon'] as String?),
            );
          })
          .where((s) => s.lat != 0.0 && s.lng != 0.0)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
