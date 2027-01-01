/// Self-hosted remote configuration loaded from the Gasofa JSON endpoint.
///
/// The last successful response is stored in SharedPreferences for one day.
/// A stale cached response is kept as a fallback when the network is unavailable.
library;

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  static const String _configUrl =
      'https://gasofas.pages.dev/v2/remote/gasofa.json';
  static const Duration _cacheDuration = Duration(days: 1);
  static const Duration _fetchTimeout = Duration(seconds: 15);

  static const String _cacheKey = 'remote_config_json';
  static const String _cacheTimestampKey = 'remote_config_timestamp';

  static const Map<String, dynamic> _defaults = <String, dynamic>{
    'api_url':
        'https://d25kv2u6jwyslle7x4nzj34piy0axsvm.lambda-url.eu-west-3.on.aws/',
    'copilot_enabled': true,
    'copilot_use_speed_model': true,
  };

  Map<String, dynamic> _config = Map<String, dynamic>.from(_defaults);
  DateTime? _fetchedAt;
  bool _hasConfig = false;
  Future<void>? _loadRequest;

  /// Loads the configuration, using the persistent cache when it is fresh.
  ///
  /// Set [forceRefresh] to bypass a fresh cache and request the endpoint again.
  /// Concurrent callers share the same request.
  Future<void> load({bool forceRefresh = false}) async {
    final activeRequest = _loadRequest;
    if (activeRequest != null) {
      await activeRequest;
      return;
    }

    final request = _load(forceRefresh: forceRefresh);
    _loadRequest = request;
    try {
      await request;
    } finally {
      if (identical(_loadRequest, request)) {
        _loadRequest = null;
      }
    }
  }

  Future<void> _load({required bool forceRefresh}) async {
    final now = DateTime.now().toUtc();
    if (!forceRefresh &&
        _hasConfig &&
        _fetchedAt != null &&
        _isFresh(_fetchedAt!, now)) {
      return;
    }

    SharedPreferences? prefs;
    Map<String, dynamic>? cachedConfig;
    DateTime? cachedAt;

    try {
      prefs = await SharedPreferences.getInstance();
      final cachedBody = prefs.getString(_cacheKey);
      final timestamp = prefs.getInt(_cacheTimestampKey);
      if (cachedBody != null && timestamp != null) {
        cachedAt = DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true);
        cachedConfig = _decodeConfig(cachedBody);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[RemoteConfig] Could not read cached config: $e');
      }
    }

    if (!forceRefresh &&
        cachedConfig != null &&
        cachedAt != null &&
        _isFresh(cachedAt, now)) {
      _config = <String, dynamic>{..._defaults, ...cachedConfig};
      _fetchedAt = cachedAt;
      _hasConfig = true;
      return;
    }

    try {
      final response = await http
          .get(Uri.parse(_configUrl))
          .timeout(_fetchTimeout);
      if (response.statusCode != 200) {
        throw FormatException(
          'Remote config returned HTTP ${response.statusCode}',
        );
      }

      final freshConfig = _decodeConfig(response.body);
      if (freshConfig == null) {
        throw const FormatException('Remote config is not a JSON object');
      }

      _config = <String, dynamic>{..._defaults, ...freshConfig};
      _fetchedAt = DateTime.now().toUtc();
      _hasConfig = true;

      if (prefs != null) {
        try {
          await prefs.setString(_cacheKey, response.body);
          await prefs.setInt(
            _cacheTimestampKey,
            _fetchedAt!.millisecondsSinceEpoch,
          );
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[RemoteConfig] Could not save cached config: $e');
          }
        }
      }
    } catch (e) {
      // Keep using the last known response, including an expired one.
      if (cachedConfig != null && cachedAt != null) {
        _config = <String, dynamic>{..._defaults, ...cachedConfig};
        _fetchedAt = cachedAt;
        _hasConfig = true;
      }
      if (kDebugMode) {
        debugPrint('[RemoteConfig] Could not fetch config: $e');
      }
    }
  }

  static bool _isFresh(DateTime timestamp, DateTime now) {
    final age = now.difference(timestamp);
    return age >= Duration.zero && age < _cacheDuration;
  }

  static Map<String, dynamic>? _decodeConfig(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {
      // Invalid cached data is ignored and replaced by a network response.
    }
    return null;
  }

  String getString(String key, [String defaultValue = '']) {
    final value = _config[key];
    if (value == null) return defaultValue;
    if (value is String) return value;
    if (value is List || value is Map) return jsonEncode(value);
    return value.toString();
  }

  bool getBool(String key, [bool defaultValue = false]) {
    final value = _config[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return defaultValue;
  }

  /// Returns a list value, also accepting legacy JSON-encoded strings.
  List<dynamic> getList(String key) {
    final value = _config[key];
    if (value is List) return List<dynamic>.from(value);
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return List<dynamic>.from(decoded);
      } catch (_) {
        // Return an empty list for malformed values.
      }
    }
    return <dynamic>[];
  }
}
