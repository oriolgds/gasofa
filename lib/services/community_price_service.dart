/// Service for community fuel price reporting and verification with Isar caching.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../models/country.dart';
import '../models/fuel_type.dart';
import '../models/community_price_entity.dart';
import '../models/fast_hash.dart';
import 'database_service.dart';
import 'analytics_service.dart';

enum CommunityPriceErrorType { dailyLimitExceeded, alreadyVoted, generic }

class CommunityPriceException implements Exception {
  final CommunityPriceErrorType type;
  final String message;

  const CommunityPriceException(this.type, [this.message = '']);

  @override
  String toString() => 'CommunityPriceException: $type ($message)';
}

class CommunityPriceService {
  static final CommunityPriceService _instance =
      CommunityPriceService._internal();
  factory CommunityPriceService() => _instance;
  CommunityPriceService._internal();

  final DatabaseService _db = DatabaseService();

  String get _apiBaseUrl {
    String url = FirebaseRemoteConfig.instance.getString('api_url');
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.endsWith('/history') || url.endsWith('/community')) {
      url = url.substring(0, url.lastIndexOf('/'));
    }
    if (!url.endsWith('/community')) {
      url = '$url/community';
    }
    return url;
  }

  String get _appToken =>
      FirebaseRemoteConfig.instance.getString('history_app_token');

  Future<String> _getUserId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        final raw =
            '${webInfo.vendor}_${webInfo.userAgent}_${webInfo.hardwareConcurrency}_${webInfo.platform}';
        return 'web_${fastHash(raw)}';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await deviceInfo.androidInfo;
        final rawId = androidInfo.id.isNotEmpty
            ? androidInfo.id
            : androidInfo.fingerprint;
        return 'android_${fastHash(rawId)}';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfo.iosInfo;
        final rawId = iosInfo.identifierForVendor ?? 'ios_device';
        return 'ios_${fastHash(rawId)}';
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityPriceService] Device info error: $e');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    String? uid = prefs.getString('user_device_id');
    if (uid == null || uid.isEmpty) {
      uid =
          'user_${DateTime.now().millisecondsSinceEpoch}_${fastHash(DateTime.now().toIso8601String())}';
      await prefs.setString('user_device_id', uid);
    }
    return uid;
  }

  Never _handleErrorResponse(http.Response response) {
    String code = '';
    String errorMsg = '';
    try {
      final data = json.decode(response.body) as Map<String, dynamic>;
      code = data['code']?.toString() ?? '';
      errorMsg = data['error']?.toString() ?? '';
    } catch (_) {}

    if (response.statusCode == 429 || code == 'DAILY_LIMIT_EXCEEDED') {
      throw CommunityPriceException(
        CommunityPriceErrorType.dailyLimitExceeded,
        errorMsg,
      );
    } else if (response.statusCode == 409 || code == 'ALREADY_VOTED') {
      throw CommunityPriceException(
        CommunityPriceErrorType.alreadyVoted,
        errorMsg,
      );
    } else {
      throw CommunityPriceException(CommunityPriceErrorType.generic, errorMsg);
    }
  }

  /// Get active community prices for [stationId].
  ///
  /// Checks local Isar cache first. If cache is fresh (< 15 mins) and not empty,
  /// returns cached list. Otherwise fetches from API.
  Future<List<CommunityPriceEntity>> getCommunityPrices(
    String stationId, {
    bool forceRefresh = false,
  }) async {
    if (stationId.isEmpty) return [];

    final cached = await _db.getCommunityPrices(stationId);
    if (!forceRefresh && cached.isNotEmpty) {
      final newestUpdate = cached
          .map((e) => e.updatedAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      if (DateTime.now().difference(newestUpdate) <
          const Duration(minutes: 15)) {
        if (kDebugMode) {
          debugPrint(
            '[CommunityPriceService] Isar hit for $stationId (${cached.length} items)',
          );
        }
        return cached;
      }
    }

    try {
      final baseUrl = _apiBaseUrl;
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: {
          'stationId': stationId,
          if (_appToken.isNotEmpty) 'token': _appToken,
        },
      );

      final response = await http
          .get(
            uri,
            headers: {if (_appToken.isNotEmpty) 'X-App-Token': _appToken},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final items = (data['items'] as List<dynamic>?) ?? [];
        final userId = await _getUserId();

        final entities = items
            .map((raw) {
              final item = raw as Map<String, dynamic>;
              final reportId =
                  item['report_id']?.toString() ??
                  '${stationId}_${item['fuel_type']}';
              final voters =
                  (item['voters'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  [];
              final likes = item['likes'] as int? ?? 1;

              return CommunityPriceEntity()
                ..id = fastHash(reportId)
                ..reportId = reportId
                ..stationId = stationId
                ..countryCode = item['country']?.toString() ?? 'ES'
                ..fuelType = item['fuel_type']?.toString() ?? 'g95'
                ..price = (item['price'] as num?)?.toDouble() ?? 0.0
                ..likes = likes
                ..isLikedByMe = voters.contains(userId)
                ..isVerified = (item['is_verified'] as bool?) ?? (likes >= 3)
                ..createdAt = DateTime.fromMillisecondsSinceEpoch(
                  ((item['created_at'] as num?)?.toInt() ?? 0) * 1000,
                )
                ..updatedAt = DateTime.now();
            })
            .where((e) => !e.isExpired && e.price > 0)
            .toList();

        if (entities.isNotEmpty) {
          await _db.saveCommunityPrices(entities);
        }
        return entities;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[CommunityPriceService] Fetch error: $e');
    }

    return cached;
  }

  /// Submit a new community price report for a station.
  Future<CommunityPriceEntity?> reportPrice({
    required String stationId,
    required Country country,
    required FuelType fuelType,
    required double price,
  }) async {
    final userId = await _getUserId();
    final reportId = '${stationId}_${fuelType.name}';

    final entity = CommunityPriceEntity()
      ..id = fastHash(reportId)
      ..reportId = reportId
      ..stationId = stationId
      ..countryCode = country.code
      ..fuelType = fuelType.name
      ..price = price
      ..likes = 1
      ..isLikedByMe = true
      ..isVerified = false
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    try {
      final baseUrl = _apiBaseUrl;
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: {if (_appToken.isNotEmpty) 'token': _appToken},
      );

      final body = json.encode({
        'station_id': stationId,
        'country': country.code,
        'fuel_type': fuelType.name,
        'price': price,
        'user_id': userId,
      });

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (_appToken.isNotEmpty) 'X-App-Token': _appToken,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 400) {
        if (kDebugMode) {
          debugPrint(
            '[CommunityPriceService] Report rejected: ${response.statusCode} ${response.body}',
          );
        }
        _handleErrorResponse(response);
      }

      // Save to local Isar DB on success
      await _db.saveCommunityPrice(entity);

      AnalyticsService.logCommunityPriceReported(
        stationId: stationId,
        fuelType: fuelType.name,
        price: price,
        country: country.code,
      );

      return entity;
    } on CommunityPriceException catch (e) {
      AnalyticsService.logCommunityPriceError(
        action: 'report',
        errorType: e.type.name,
        stationId: stationId,
        fuelType: fuelType.name,
        errorMessage: e.message,
      );
      rethrow;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityPriceService] Report sync error: $e');
      }
      AnalyticsService.logCommunityPriceError(
        action: 'report',
        errorType: CommunityPriceErrorType.generic.name,
        stationId: stationId,
        fuelType: fuelType.name,
        errorMessage: e.toString(),
      );
      throw const CommunityPriceException(CommunityPriceErrorType.generic);
    }
  }

  /// Like/vote for a community price report.
  Future<CommunityPriceEntity> likePrice(CommunityPriceEntity entity) async {
    if (entity.isLikedByMe) return entity;

    final userId = await _getUserId();
    final originalLikes = entity.likes;
    final originalLiked = entity.isLikedByMe;

    entity.likes++;
    entity.isLikedByMe = true;
    if (entity.likes >= 3) {
      entity.isVerified = true;
    }
    entity.updatedAt = DateTime.now();

    // Optimistic local update
    await _db.saveCommunityPrice(entity);

    try {
      final baseUrl = '$_apiBaseUrl/community/like';
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: {if (_appToken.isNotEmpty) 'token': _appToken},
      );

      final body = json.encode({
        'report_id': entity.reportId,
        'station_id': entity.stationId,
        'fuel_type': entity.fuelType,
        'user_id': userId,
      });

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (_appToken.isNotEmpty) 'X-App-Token': _appToken,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 400) {
        if (kDebugMode) {
          debugPrint(
            '[CommunityPriceService] Like rejected: ${response.statusCode} ${response.body}',
          );
        }
        // Revert optimistic count and state
        entity.likes = originalLikes;
        entity.isLikedByMe = originalLiked;
        await _db.saveCommunityPrice(entity);

        _handleErrorResponse(response);
      }

      AnalyticsService.logCommunityPriceLiked(
        stationId: entity.stationId,
        fuelType: entity.fuelType,
        reportId: entity.reportId,
        likesCount: entity.likes,
      );
    } on CommunityPriceException catch (e) {
      AnalyticsService.logCommunityPriceError(
        action: 'like',
        errorType: e.type.name,
        stationId: entity.stationId,
        fuelType: entity.fuelType,
        errorMessage: e.message,
      );
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('[CommunityPriceService] Like sync error: $e');
      entity.likes = originalLikes;
      entity.isLikedByMe = originalLiked;
      await _db.saveCommunityPrice(entity);
      AnalyticsService.logCommunityPriceError(
        action: 'like',
        errorType: CommunityPriceErrorType.generic.name,
        stationId: entity.stationId,
        fuelType: entity.fuelType,
        errorMessage: e.toString(),
      );
      throw const CommunityPriceException(CommunityPriceErrorType.generic);
    }

    return entity;
  }

  /// Bulk fetch and sync verified community prices for [country] into local Isar DB.
  /// Made once per station list load / sync to ensure high performance with 1 network call.
  Future<List<CommunityPriceEntity>> syncVerifiedPrices({
    String country = 'ES',
  }) async {
    try {
      final baseUrl = _apiBaseUrl;
      final uri = Uri.parse(baseUrl).replace(
        queryParameters: {
          'verifiedOnly': 'true',
          'country': country,
          if (_appToken.isNotEmpty) 'token': _appToken,
        },
      );

      final response = await http
          .get(
            uri,
            headers: {if (_appToken.isNotEmpty) 'X-App-Token': _appToken},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final items = (data['items'] as List<dynamic>?) ?? [];
        final userId = await _getUserId();

        final entities = items
            .map((raw) {
              final item = raw as Map<String, dynamic>;
              final stationId = item['station_id']?.toString() ?? '';
              final reportId =
                  item['report_id']?.toString() ??
                  '${stationId}_${item['fuel_type']}';
              final voters =
                  (item['voters'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  [];
              final likes = item['likes'] as int? ?? 1;

              return CommunityPriceEntity()
                ..id = fastHash(reportId)
                ..reportId = reportId
                ..stationId = stationId
                ..countryCode = item['country']?.toString() ?? country
                ..fuelType = item['fuel_type']?.toString() ?? 'g95'
                ..price = (item['price'] as num?)?.toDouble() ?? 0.0
                ..likes = likes
                ..isLikedByMe = voters.contains(userId)
                ..isVerified = (item['is_verified'] as bool?) ?? (likes >= 3)
                ..createdAt = DateTime.fromMillisecondsSinceEpoch(
                  ((item['created_at'] as num?)?.toInt() ?? 0) * 1000,
                )
                ..updatedAt = DateTime.now();
            })
            .where((e) => !e.isExpired && e.price > 0 && e.stationId.isNotEmpty)
            .toList();

        if (entities.isNotEmpty) {
          await _db.saveCommunityPrices(entities);
          if (kDebugMode) {
            debugPrint(
              '[CommunityPriceService] Synced ${entities.length} verified community prices into Isar',
            );
          }
        }
        return entities;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CommunityPriceService] syncVerifiedPrices error: $e');
      }
    }
    return [];
  }
}
