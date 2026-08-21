import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:gasofa/models/announcement.dart';
import 'package:gasofa/providers/announcements_provider.dart';
import 'package:gasofa/services/preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Gasofa',
      packageName: 'com.gasofa.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('Announcement Model', () {
    test('parses past, present, and future dates correctly', () {
      final pastJson = {
        'id': 'past_1',
        'type': 'page_only',
        'title': 'Past announcement',
        'created_at': '2020-01-01T00:00:00Z',
      };
      final futureJson = {
        'id': 'future_1',
        'type': 'modal',
        'title': 'Future announcement',
        'created_at': '2099-01-01T00:00:00Z',
      };
      final invalidDateJson = {
        'id': 'invalid_date',
        'type': 'overlay',
        'title': 'Invalid date announcement',
        'created_at': 'not-a-valid-date',
      };

      final past = Announcement.fromJson(pastJson);
      final future = Announcement.fromJson(futureJson);
      final invalid = Announcement.fromJson(invalidDateJson);

      expect(past.createdAt.isBefore(DateTime.now()), isTrue);
      expect(future.createdAt.isAfter(DateTime.now()), isTrue);
      expect(invalid.createdAt, isNotNull);
    });
  });

  group('AnnouncementsProvider future date filtering', () {
    test('announcements getter hides announcements with future dates', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.getInstance();
      final provider = AnnouncementsProvider(prefs, autoInit: false);

      final now = DateTime.now();
      final pastAnnouncement = Announcement(
        id: 'past',
        type: 'page_only',
        title: 'Past',
        createdAt: now.subtract(const Duration(days: 1)),
      );
      final futureAnnouncement = Announcement(
        id: 'future',
        type: 'page_only',
        title: 'Future',
        createdAt: now.add(const Duration(days: 1)),
      );
      final todayAnnouncement = Announcement(
        id: 'today',
        type: 'page_only',
        title: 'Today',
        createdAt: now.subtract(const Duration(minutes: 5)),
      );

      provider.setAnnouncementsForTesting([
        pastAnnouncement,
        futureAnnouncement,
        todayAnnouncement,
      ]);

      expect(provider.announcements.length, 2);
      expect(provider.announcements.map((a) => a.id), containsAll(['past', 'today']));
      expect(provider.announcements.map((a) => a.id), isNot(contains('future')));
    });

    test('unseenAnnouncements and markAllAsSeen only operate on active announcements', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.getInstance();
      final provider = AnnouncementsProvider(prefs, autoInit: false);

      final now = DateTime.now();
      final pastAnnouncement = Announcement(
        id: 'past_modal',
        type: 'modal',
        title: 'Past Modal',
        createdAt: now.subtract(const Duration(hours: 2)),
      );
      final futureAnnouncement = Announcement(
        id: 'future_modal',
        type: 'modal',
        title: 'Future Modal',
        createdAt: now.add(const Duration(hours: 2)),
      );

      provider.setAnnouncementsForTesting([
        pastAnnouncement,
        futureAnnouncement,
      ]);

      // Unseen announcements should not include future announcements
      expect(provider.unseenAnnouncements.length, 1);
      expect(provider.unseenAnnouncements.first.id, 'past_modal');
      expect(provider.getNewestUnseenModal()?.id, 'past_modal');

      // Marking all as seen should only mark past_modal
      await provider.markAllAsSeen();
      expect(provider.unseenAnnouncements, isEmpty);
      expect(prefs.seenAnnouncementIds, contains('past_modal'));
      expect(prefs.seenAnnouncementIds, isNot(contains('future_modal')));
    });
  });
}
