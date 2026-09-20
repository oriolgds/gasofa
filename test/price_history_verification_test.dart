import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gasofa/services/cloudflare_verification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Verification and fallback token tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('CloudflareVerificationService generates valid fallback token on non-web platforms', () async {
      final service = CloudflareVerificationService();
      final token = await service.getCloudflareToken();

      expect(token, isNotNull);
      expect(token!.startsWith('cf_web_'), isTrue);

      final parts = token.split('_');
      expect(parts.length, greaterThanOrEqualTo(3));

      // Verify timestamp is recent (within 5 seconds)
      final timestamp = int.tryParse(parts[2]);
      expect(timestamp, isNotNull);
      final now = DateTime.now().millisecondsSinceEpoch;
      expect((now - timestamp!).abs(), lessThan(5000));
    });

    test('CloudflareVerificationService caches and reuses token within 1 hour', () async {
      final service = CloudflareVerificationService();
      final token1 = await service.getCloudflareToken();
      final token2 = await service.getCloudflareToken();

      expect(token1, equals(token2));
    });
  });
}
