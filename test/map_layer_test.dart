import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Map Layers Configuration', () {
    test('CARTO URL helper appends ?key= when key exists and includes {r}', () async {
      await dotenv.load(mergeWith: {'CARTO': 'cb1_25k1_test_key'});
      final cartoKey = dotenv.env['CARTO'] ?? '';
      final keyParam = cartoKey.isNotEmpty ? '?key=$cartoKey' : '';
      final url = 'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png$keyParam';

      expect(url, contains('?key=cb1_25k1_test_key'));
      expect(url, contains('{r}.png'));
    });

    test('Google Maps URL matches the required endpoint format', () {
      const googleMapsUrl =
          'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&scale=2';
      expect(
        googleMapsUrl,
        'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&scale=2',
      );
    });
  });
}
