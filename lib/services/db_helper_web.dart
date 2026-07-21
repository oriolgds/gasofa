// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'package:flutter/foundation.dart';

Future<void> deleteWebIndexedDB() async {
  try {
    final idb = html.window.indexedDB;
    if (idb != null) {
      final dbNames = [
        'default',
        'isar',
        'default.sqlite',
        '/default.sqlite',
        'default.isar',
        'EuStat',
      ];
      for (final name in dbNames) {
        try {
          idb.deleteDatabase(name);
        } catch (_) {}
      }
    }
  } catch (e) {
    debugPrint('Failed to delete web IndexedDB: $e');
  }
}
