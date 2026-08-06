import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/announcement.dart';
import '../services/preferences_service.dart';

class AnnouncementsProvider extends ChangeNotifier {
  final FirebaseRemoteConfig _remoteConfig;
  final PreferencesService _prefsService;

  List<Announcement> _announcements = [];
  bool _isLoading = true;

  List<Announcement> get announcements => _announcements;
  bool get isLoading => _isLoading;

  AnnouncementsProvider(this._prefsService)
    : _remoteConfig = FirebaseRemoteConfig.instance {
    _init();
  }

  Future<void> _init() async {
    try {
      await _remoteConfig.setDefaults({
        'api_url':
            'https://d25kv2u6jwyslle7x4nzj34piy0axsvm.lambda-url.eu-west-3.on.aws/',
        'copilot_use_speed_model': true,
      });

      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(minutes: 1),
          minimumFetchInterval: kDebugMode
              ? const Duration(seconds: 1)
              : const Duration(days: 1),
        ),
      );

      await _remoteConfig.fetchAndActivate();
      await _parseAnnouncements();
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error initializing Remote Config: $e");
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _parseAnnouncements() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      final jsonString = _remoteConfig.getString('announcements');
      if (jsonString.isNotEmpty) {
        final List<dynamic> decodedList = jsonDecode(jsonString);
        final parsedAnnouncements = decodedList
            .map((json) => Announcement.fromJson(json))
            .toList();

        _announcements = parsedAnnouncements.where((a) {
          if (a.version == null || a.version!.isEmpty) return true;
          return _isVersionGreaterOrEqual(appVersion, a.version!);
        }).toList();

        // Order by date descending (newest first)
        _announcements.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error parsing announcements JSON: $e");
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _isVersionGreaterOrEqual(String appVersion, String requiredVersion) {
    try {
      final appParts = appVersion
          .split('+')[0]
          .split('-')[0]
          .split('.')
          .map(int.parse)
          .toList();
      final reqParts = requiredVersion
          .split('+')[0]
          .split('-')[0]
          .split('.')
          .map(int.parse)
          .toList();

      for (int i = 0; i < 3; i++) {
        final a = i < appParts.length ? appParts[i] : 0;
        final r = i < reqParts.length ? reqParts[i] : 0;
        if (a > r) return true;
        if (a < r) return false;
      }
      return true; // Equal
    } catch (e) {
      return true; // If parsing fails, show it by default to be safe
    }
  }

  List<Announcement> get unseenAnnouncements {
    final seenIds = _prefsService.seenAnnouncementIds;
    return _announcements.where((a) => !seenIds.contains(a.id)).toList();
  }

  Announcement? getNewestUnseenModal() {
    try {
      return unseenAnnouncements.firstWhere((a) => a.type == 'modal');
    } catch (e) {
      return null;
    }
  }

  Announcement? getNewestUnseenOverlay() {
    try {
      return unseenAnnouncements.firstWhere((a) => a.type == 'overlay');
    } catch (e) {
      return null;
    }
  }

  Future<void> markAsSeen(String id) async {
    final seenIds = Set<String>.from(_prefsService.seenAnnouncementIds);
    if (seenIds.add(id)) {
      await _prefsService.setSeenAnnouncementIds(seenIds.toList());
      notifyListeners();
    }
  }

  Future<void> markAllAsSeen() async {
    final seenIds = _announcements.map((a) => a.id).toList();
    await _prefsService.setSeenAnnouncementIds(seenIds);
    notifyListeners();
  }
}
