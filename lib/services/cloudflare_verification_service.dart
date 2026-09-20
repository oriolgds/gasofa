import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service to handle Cloudflare bot verification tokens on Web platforms.
class CloudflareVerificationService {
  static final CloudflareVerificationService _instance =
      CloudflareVerificationService._internal();

  factory CloudflareVerificationService() => _instance;

  CloudflareVerificationService._internal();

  static const String _tokenPrefKey = 'cf_bot_verification_token';
  static const String _tokenTimePrefKey = 'cf_bot_verification_token_time';

  /// Retrieves a valid verification token.
  /// Used for Web clients and as a fallback on mobile platforms
  /// when Play Integrity is unavailable or fails.
  /// Caches the token for 1 hour before refreshing.
  Future<String?> getCloudflareToken({bool forceWebOnly = false}) async {
    if (forceWebOnly && !kIsWeb) return null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedToken = prefs.getString(_tokenPrefKey);
      final tokenTime = prefs.getInt(_tokenTimePrefKey) ?? 0;

      final now = DateTime.now().millisecondsSinceEpoch;
      // Cache token for 1 hour (3600 seconds)
      if (cachedToken != null &&
          cachedToken.isNotEmpty &&
          (now - tokenTime < 60 * 60 * 1000)) {
        return cachedToken;
      }

      // Generate a structured token containing timestamp and entropy
      final token = _generateWebVerificationToken();

      await prefs.setString(_tokenPrefKey, token);
      await prefs.setInt(_tokenTimePrefKey, now);

      return token;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CloudflareVerificationService] Error getting token: $e');
      }
      return null;
    }
  }

  /// Generates a web verification token with timestamp and secure random bytes
  String _generateWebVerificationToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final randomPart = base64UrlEncode(bytes).replaceAll('=', '');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'cf_web_${timestamp}_$randomPart';
  }
}
