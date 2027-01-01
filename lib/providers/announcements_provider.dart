import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/announcement.dart';
import '../services/preferences_service.dart';
import '../services/remote_config_service.dart';

class AnnouncementsProvider extends ChangeNotifier {
  final RemoteConfigService _remoteConfig;
  final PreferencesService _prefsService;

  static const int _defaultAnnouncementsMaxDays = 30;

  List<Announcement> _rawAnnouncements = [];
  bool _isLoading = true;

  List<Announcement> get announcements {
    final now = DateTime.now();
    return _rawAnnouncements.where((a) => !a.createdAt.isAfter(now)).toList();
  }

  int get announcementsMaxDays {
    final maxDays = int.tryParse(
      _remoteConfig.getString('announcementsMaxDays'),
    );
    return maxDays != null && maxDays >= 0
        ? maxDays
        : _defaultAnnouncementsMaxDays;
  }

  List<Announcement> get recentAnnouncements =>
      _announcementsByAge(older: false);

  List<Announcement> get olderAnnouncements => _announcementsByAge(older: true);

  List<Announcement> _announcementsByAge({required bool older}) {
    final cutoff = DateTime.now().subtract(
      Duration(days: announcementsMaxDays),
    );
    return announcements.where((announcement) {
      final isOlder = announcement.createdAt.isBefore(cutoff);
      return older ? isOlder : !isOlder;
    }).toList();
  }

  bool get isLoading => _isLoading;

  AnnouncementsProvider(
    this._prefsService, {
    RemoteConfigService? remoteConfig,
    bool autoInit = true,
  }) : _remoteConfig = remoteConfig ?? RemoteConfigService() {
    if (autoInit) {
      _init();
    } else {
      _isLoading = false;
    }
  }

  @visibleForTesting
  void setAnnouncementsForTesting(List<Announcement> announcements) {
    _rawAnnouncements = List.from(announcements);
    _rawAnnouncements.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _init() async {
    try {
      await _remoteConfig.load();
      await _parseAnnouncements();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error initializing remote config: $e');
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    try {
      await _remoteConfig.load(forceRefresh: true);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error fetching remote config on refresh: $e');
      }
    }
    await _parseAnnouncements();
  }

  Future<void> _parseAnnouncements() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final appVersion = packageInfo.version;

      final decodedList = _remoteConfig.getList('announcements');
      final parsedAnnouncements = decodedList
          .whereType<Map>()
          .map((json) => Announcement.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      _rawAnnouncements = parsedAnnouncements.where((a) {
        if (a.version == null || a.version!.isEmpty) return true;
        return _isVersionGreaterOrEqual(appVersion, a.version!);
      }).toList();

      // Order by date descending (newest first)
      _rawAnnouncements.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // New users should not be overwhelmed by the existing announcements.
      if (_prefsService.isFirstSession) {
        await markAllAsSeen();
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
    return announcements.where((a) => !seenIds.contains(a.id)).toList();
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
    final seenIds = Set<String>.from(_prefsService.seenAnnouncementIds);
    seenIds.addAll(announcements.map((a) => a.id));
    await _prefsService.setSeenAnnouncementIds(seenIds.toList());
    notifyListeners();
  }
}
