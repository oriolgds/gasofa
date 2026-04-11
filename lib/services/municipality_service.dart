/// Service to resolve the numeric IDMunicipio from a municipality name.
/// Used as a fallback when the station's municipioId is not yet stored in the
/// local Isar cache (i.e. before the schema migration populates the field).
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';

class MunicipalityService {
  static final MunicipalityService _instance = MunicipalityService._internal();
  factory MunicipalityService() => _instance;
  MunicipalityService._internal();

  static const String _listadosBase =
      '${ApiConstants.baseUrl}/Listados/MunicipiosPorProvincia/';

  // provinceCode → normalizedMunicipioName → IDMunicipio
  final Map<String, Map<String, String>> _cache = {};
  // In-flight fetches to prevent duplicate requests for the same province
  final Map<String, Future<Map<String, String>>> _pending = {};

  /// Returns the IDMunicipio for [municipioName] in [provinceName], or null
  /// if it cannot be resolved.
  Future<String?> getMunicipioId(
    String municipioName,
    String provinceName,
  ) async {
    final code = _getProvinceCode(provinceName);
    if (code == null) {
      if (kDebugMode) {
        print('[MunicipalityService] Unknown province: "$provinceName"');
      }
      return null;
    }

    final municipios = await _fetchMunicipioMap(code);
    return municipios[_normalize(municipioName)];
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Resolves a province NAME (e.g. "BARCELONA" or "Barcelona") to its 2-digit
  /// code using the [provincesCodes] constant.
  String? _getProvinceCode(String provinceName) {
    final needle = _normalize(provinceName);
    for (final entry in provincesCodes.entries) {
      if (_normalize(entry.value) == needle) return entry.key;
    }
    return null;
  }

  /// Returns (and caches) the municipio map for [provinceCode].
  Future<Map<String, String>> _fetchMunicipioMap(String provinceCode) async {
    if (_cache.containsKey(provinceCode)) return _cache[provinceCode]!;
    if (_pending.containsKey(provinceCode)) return _pending[provinceCode]!;

    final future = _doFetch(provinceCode);
    _pending[provinceCode] = future;
    try {
      final result = await future;
      _cache[provinceCode] = result;
      return result;
    } finally {
      _pending.remove(provinceCode);
    }
  }

  Future<Map<String, String>> _doFetch(String provinceCode) async {
    final url = Uri.parse('$_listadosBase$provinceCode');
    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return {};

      final List<dynamic> data = json.decode(response.body);
      final result = <String, String>{};
      for (final item in data) {
        final name = (item['Municipio'] as String? ?? '').trim();
        final id = (item['IDMunicipio'] as String? ?? '').trim();
        if (name.isNotEmpty && id.isNotEmpty) {
          result[_normalize(name)] = id;
        }
      }
      if (kDebugMode) {
        print('[MunicipalityService] Loaded ${result.length} municipios for province $provinceCode');
      }
      return result;
    } catch (e) {
      if (kDebugMode) {
        print('[MunicipalityService] Error fetching province $provinceCode: $e');
      }
      return {};
    }
  }

  /// Normalises a string for fuzzy matching: lowercase, strip accents.
  String _normalize(String s) => s
      .toLowerCase()
      .trim()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('à', 'a')
      .replaceAll('è', 'e')
      .replaceAll('ï', 'i')
      .replaceAll('ò', 'o')
      .replaceAll('ñ', 'n')
      .replaceAll('ç', 'c')
      .replaceAll('·', '.');
}
