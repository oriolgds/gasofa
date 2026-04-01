/// Preferences service for first-launch detection and settings
library;

import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyFirstLaunch = 'first_launch_completed';
  static const String _keyDefaultProvince = 'default_province';

  // Tutorial keys
  static const String _keyHasSeenMainTutorial = 'has_seen_main_tutorial';
  static const String _keyHasSeenMoreTutorial = 'has_seen_more_tutorial';
  static const String _keyHasSeenDetailTutorial = 'has_seen_detail_tutorial';

  // Review keys
  static const String _keyAppLaunchCount = 'app_launch_count';
  static const String _keyReviewDeclinedForever = 'review_declined_forever';
  static const String _keyReviewLaterDate = 'review_later_date';

  static PreferencesService? _instance;
  late SharedPreferences _prefs;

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

  // --- Tutorials ---

  bool get hasSeenMainTutorial => _prefs.getBool(_keyHasSeenMainTutorial) ?? false;

  Future<void> setHasSeenMainTutorial() async {
    await _prefs.setBool(_keyHasSeenMainTutorial, true);
  }

  bool get hasSeenMoreTutorial => _prefs.getBool(_keyHasSeenMoreTutorial) ?? false;

  Future<void> setHasSeenMoreTutorial() async {
    await _prefs.setBool(_keyHasSeenMoreTutorial, true);
  }

  bool get hasSeenDetailTutorial => _prefs.getBool(_keyHasSeenDetailTutorial) ?? false;

  Future<void> setHasSeenDetailTutorial() async {
    await _prefs.setBool(_keyHasSeenDetailTutorial, true);
  }

  Future<void> skipAllTutorials() async {
    await _prefs.setBool(_keyHasSeenMainTutorial, true);
    await _prefs.setBool(_keyHasSeenMoreTutorial, true);
    await _prefs.setBool(_keyHasSeenDetailTutorial, true);
  }

  String? get defaultProvince => _prefs.getString(_keyDefaultProvince);

  Future<void> setDefaultProvince(String? province) async {
    if (province != null) {
      await _prefs.setString(_keyDefaultProvince, province);
    } else {
      await _prefs.remove(_keyDefaultProvince);
    }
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
}
