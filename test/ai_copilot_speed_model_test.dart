import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/services/ai_copilot_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiCopilotService Speed Model fetching', () {
    test('AiCopilotService instance exists and initializes', () {
      final service = AiCopilotService();
      expect(service, isNotNull);
    });

    test('Reasoning / Chain-of-Thought text is properly cleaned', () {
      const rawText =
          'We need to produce a short advice 2-3 lines, clear, direct, mention predicted prices if relevant. '
          'The trend is decreasing, predictions show price dropping each day from 1.585 to 1.560. So better wait. '
          'Provide friendly tone, emoji. Must be Spanish. Provide maybe 2 lines. '
          'Let\'s do: "Hoy el diesel está en torno a 1.585€ pero la predicción muestra que bajará a 1.560€ el 15/8, así que mejor esperar unos días y repostar el jueves. ⛽". '
          'Ensure we don\'t invent price today; we only have relative position 82';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(
        cleaned,
        equals(
          'Hoy el diesel está en torno a 1.585€ pero la predicción muestra que bajará a 1.560€ el 15/8, así que mejor esperar unos días y repostar el jueves. ⛽',
        ),
      );
    });
  });
}
