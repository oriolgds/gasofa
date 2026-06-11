/// Service that fetches city/place autocomplete suggestions via the
/// free Photon API (based on OpenStreetMap) — no API key required.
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

  static const String _baseUrl = 'https://photon.komoot.io/api/';

  /// Return up to [limit] place suggestions for [query] across Spain, Portugal, and France.
  Future<List<PlaceSuggestion>> getSuggestions(
    String query, {
    int limit = 5,
  }) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': query,
          'limit': '$limit',
          'bbox': '-10.0,35.0,10.0,52.0', // Approx bbox for ES, PT, FR
          'osm_tag': ['place:city', 'place:town', 'place:village'],
        },
      );

      final response = await http
          .get(uri, headers: {'User-Agent': 'Gasofa/1.0 (gasofa.es)'})
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) return [];

      final data = json.decode(response.body);
      final features = data['features'] as List<dynamic>? ?? [];

      return features
          .map((item) {
            final properties =
                item['properties'] as Map<String, dynamic>? ?? {};
            final geometry = item['geometry'] as Map<String, dynamic>? ?? {};

            final city = properties['name'] as String? ?? '';
            final state = properties['state'] as String? ?? '';
            final country = properties['country'] as String? ?? '';

            final displayName = [
              city,
              state,
            ].where((s) => s.isNotEmpty).join(', ');

            final fullName = [
              city,
              state,
              country,
            ].where((s) => s.isNotEmpty).join(', ');

            double lat = 0.0;
            double lng = 0.0;
            final coords = geometry['coordinates'] as List<dynamic>?;
            if (coords != null && coords.length == 2) {
              lng = (coords[0] as num).toDouble();
              lat = (coords[1] as num).toDouble();
            }

            return PlaceSuggestion(
              displayName: displayName.isNotEmpty ? displayName : fullName,
              fullName: fullName,
              lat: lat,
              lng: lng,
            );
          })
          .where(
            (s) =>
                s.lat != 0.0 &&
                s.lng != 0.0 &&
                s.lat.isFinite &&
                s.lng.isFinite,
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}
