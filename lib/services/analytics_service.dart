import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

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
}
