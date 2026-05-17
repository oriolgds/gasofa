/// Preferences service for first-launch detection and settings
library;

import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFirstLaunch = 'first_launch_completed';
  static const String _keyDefaultProvince = 'default_province';
  static const String _keySelectedCountry = 'selected_country';

  // Review keys
  static const String _keyAppLaunchCount = 'app_launch_count';
  static const String _keyReviewDeclinedForever = 'review_declined_forever';
  static const String _keyReviewLaterDate = 'review_later_date';

  static PreferencesService? _instance;
  late SharedPreferences _prefs;

  bool isFirstSession = false;

  PreferencesService._();

  static Future<PreferencesService> getInstance() async {
    if (_instance == null) {
      _instance = PreferencesService._();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  bool get isFirstLaunch => !(_prefs.getBool(_keyFirstLaunch) ?? false);

  Future<void> completeFirstLaunch() async {
    await _prefs.setBool(_keyFirstLaunch, true);
  }

  String? get defaultProvince => _prefs.getString(_keyDefaultProvince);

  Future<void> setDefaultProvince(String? province) async {
    if (province != null) {
      await _prefs.setString(_keyDefaultProvince, province);
    } else {
      await _prefs.remove(_keyDefaultProvince);
    }
  }

  /// Selected country code (ES, PT, FR, GB, IT). Null means not set yet.
  String? get selectedCountry => _prefs.getString(_keySelectedCountry);

  Future<void> setSelectedCountry(String countryCode) async {
    await _prefs.setString(_keySelectedCountry, countryCode);
  }

  // --- Review Settings ---

  int get appLaunchCount => _prefs.getInt(_keyAppLaunchCount) ?? 0;

  Future<void> incrementAppLaunchCount() async {
    final count = appLaunchCount + 1;
    await _prefs.setInt(_keyAppLaunchCount, count);
  }

  bool get reviewDeclinedForever =>
      _prefs.getBool(_keyReviewDeclinedForever) ?? false;

  Future<void> setReviewDeclinedForever() async {
    await _prefs.setBool(_keyReviewDeclinedForever, true);
  }

  DateTime? get reviewLaterDate {
    final ms = _prefs.getInt(_keyReviewLaterDate);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setReviewLaterDate(DateTime date) async {
    await _prefs.setInt(_keyReviewLaterDate, date.millisecondsSinceEpoch);
  }

  // --- Historical Price Fetch Settings ---
  static const String _keyLastHistoricalFetchPrefix = 'last_historical_fetch_';

  DateTime? getLastHistoricalFetchTime(String stationId) {
    final ms = _prefs.getInt('$_keyLastHistoricalFetchPrefix$stationId');
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setLastHistoricalFetchTime(
    String stationId,
    DateTime date,
  ) async {
    await _prefs.setInt(
      '$_keyLastHistoricalFetchPrefix$stationId',
      date.millisecondsSinceEpoch,
    );
  }

  // --- Tutorial Settings ---

  static const String _keyTutorialCompleted = 'tutorial_completed';

  bool get isTutorialCompleted =>
      _prefs.getBool(_keyTutorialCompleted) ?? false;

  Future<void> completeTutorial() async {
    await _prefs.setBool(_keyTutorialCompleted, true);
  }

  Future<void> resetTutorial() async {
    await _prefs.remove(_keyTutorialCompleted);
  }

  // --- Announcements Settings ---
  static const String _keySeenAnnouncements = 'seen_announcements';

  List<String> get seenAnnouncementIds =>
      _prefs.getStringList(_keySeenAnnouncements) ?? [];

  Future<void> setSeenAnnouncementIds(List<String> ids) async {
    await _prefs.setStringList(_keySeenAnnouncements, ids);
  }
}
