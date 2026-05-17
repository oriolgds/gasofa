import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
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
        'history_url':
            'https://jif5weqh2zuxgm2oaouhhwjwx40opxqg.lambda-url.eu-west-3.on.aws/',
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
      _parseAnnouncements();
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error initializing Remote Config: $e");
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  void _parseAnnouncements() {
    try {
      final jsonString = _remoteConfig.getString('announcements');
      if (jsonString.isNotEmpty) {
        final List<dynamic> decodedList = jsonDecode(jsonString);
        _announcements = decodedList
            .map((json) => Announcement.fromJson(json))
            .toList();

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
