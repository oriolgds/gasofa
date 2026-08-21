import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gasofa/services/preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PreferencesService - Map Layer Settings', () {
    test('default map layer index is 0', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.getInstance();
      expect(prefs.selectedMapLayerIndex, 0);
    });

    test('persists and retrieves selected map layer index', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesService.getInstance();
      await prefs.setSelectedMapLayerIndex(4);
      expect(prefs.selectedMapLayerIndex, 4);
    });
  });
}
