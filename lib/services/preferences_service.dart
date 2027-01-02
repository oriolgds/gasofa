/// Preferences service for first-launch detection and settings
library;

import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFirstLaunch = 'first_launch_completed';
  static const String _keyDefaultProvince = 'default_province';
  static const String _keySelectedCountry = 'selected_country';

  // Copilot Vehicle Settings
  static const String _keyTankCapacity = 'tank_capacity';
  static const String _keyFuelConsumption = 'fuel_consumption';
  static const String _keyFuelFraction = 'fuel_fraction';
  static const String _keyIsRoundTrip = 'is_round_trip';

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

  // --- Station Data Cache Timestamps ---
  static const String _keyStationCachePrefix = 'last_station_fetch_';

  DateTime? getStationCacheTimestamp(String key) {
    final ms = _prefs.getInt('$_keyStationCachePrefix$key');
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> setStationCacheTimestamp(String key, DateTime date) async {
    await _prefs.setInt(
      '$_keyStationCachePrefix$key',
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

  // --- Vehicle Settings ---

  double get tankCapacity => _prefs.getDouble(_keyTankCapacity) ?? 50.0;

  Future<void> setTankCapacity(double liters) async {
    await _prefs.setDouble(_keyTankCapacity, liters);
  }

  double get fuelConsumption => _prefs.getDouble(_keyFuelConsumption) ?? 6.5;

  Future<void> setFuelConsumption(double lPer100km) async {
    await _prefs.setDouble(_keyFuelConsumption, lPer100km);
  }

  double get fuelFraction => _prefs.getDouble(_keyFuelFraction) ?? 0.5;

  Future<void> setFuelFraction(double fraction) async {
    await _prefs.setDouble(_keyFuelFraction, fraction);
  }

  bool get isRoundTrip => _prefs.getBool(_keyIsRoundTrip) ?? false;

  Future<void> setIsRoundTrip(bool isRoundTrip) async {
    await _prefs.setBool(_keyIsRoundTrip, isRoundTrip);
  }

  // --- Map Settings ---
  static const String _keySelectedMapLayer = 'selected_map_layer_index';

  int get selectedMapLayerIndex => _prefs.getInt(_keySelectedMapLayer) ?? 0;

  Future<void> setSelectedMapLayerIndex(int index) async {
    await _prefs.setInt(_keySelectedMapLayer, index);
  }

  // --- App Bar Showcase Settings ---
  static const String _keyLastShowcaseTarget = 'last_showcase_target';

  String? get lastShowcaseTarget => _prefs.getString(_keyLastShowcaseTarget);

  Future<void> setLastShowcaseTarget(String target) async {
    await _prefs.setString(_keyLastShowcaseTarget, target);
  }
}
