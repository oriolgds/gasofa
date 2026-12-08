import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  static FirebaseAnalytics get analytics => _analytics;

  static Future<void> init() async {
    await _analytics.setAnalyticsCollectionEnabled(true);
    await _analytics.logAppOpen();
  }

  static Future<void> logPageView(String pageName) async {
    await _analytics.logEvent(
      name: 'page_view',
      parameters: {'page_name': pageName},
    );
  }

  static Future<void> logFilterChanged(
    String filterName, [
    dynamic value,
  ]) async {
    await _analytics.logEvent(
      name: 'filter_changed',
      parameters: {
        'filter_name': filterName,
        if (value != null) 'value': value.toString(),
      },
    );
  }

  static Future<void> logMapZoomOut(double zoom) async {
    await _analytics.logEvent(
      name: 'map_zoom_out',
      parameters: {'zoom_level': zoom},
    );
  }

  static Future<void> logCardConfigured({required bool isEditing}) async {
    await _analytics.logEvent(
      name: 'card_configured',
      parameters: {'is_editing': isEditing.toString()},
    );
  }

  static Future<void> logEvent(
    String name, [
    Map<String, Object>? parameters,
  ]) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  static Future<void> logCommunityPriceReported({
    required String stationId,
    required String fuelType,
    required double price,
    required String country,
  }) async {
    await _analytics.logEvent(
      name: 'community_price_reported',
      parameters: {
        'station_id': stationId,
        'fuel_type': fuelType,
        'price': price,
        'country': country,
      },
    );
  }

  static Future<void> logCommunityPriceLiked({
    required String stationId,
    required String fuelType,
    required String reportId,
    required int likesCount,
  }) async {
    await _analytics.logEvent(
      name: 'community_price_liked',
      parameters: {
        'station_id': stationId,
        'fuel_type': fuelType,
        'report_id': reportId,
        'likes_count': likesCount,
      },
    );
  }

  static Future<void> logCommunityPriceError({
    required String action,
    required String errorType,
    String? stationId,
    String? fuelType,
    String? errorMessage,
  }) async {
    await _analytics.logEvent(
      name: 'community_price_error',
      parameters: {
        'action': action,
        'error_type': errorType,
        'station_id': ?stationId,
        'fuel_type': ?fuelType,
        if (errorMessage != null && errorMessage.isNotEmpty)
          'error_message': errorMessage,
      },
    );
  }
}
