import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/services/ai_copilot_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiCopilotService Speed Model fetching', () {
    test('AiCopilotService instance exists and initializes', () {
      final service = AiCopilotService();
      expect(service, isNotNull);
    });
  });
}
