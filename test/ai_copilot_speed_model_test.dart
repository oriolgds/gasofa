import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/services/ai_copilot_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiCopilotService Speed Model fetching & Sanitization', () {
    test('AiCopilotService instance exists and initializes', () {
      final service = AiCopilotService();
      expect(service, isNotNull);
    });

    test('Reasoning / Chain-of-Thought text is properly cleaned (standard quote)', () {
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

    test('Reasoning text from user screenshot (unclosed quote due to token limit) is cleaned', () {
      const rawText =
          'We need to produce advice in Spanish, short 2-3 lines, clear, direct, mention predicted prices if relevant. '
          'Use emojis. No English, no reasoning. Must be only final answer. Let\'s craft: '
          'Since price is rising and predicted to increase each day, better to fill today. '
          'Mention current price? Not given but relative position 100% meaning at max of month, so price high now but will go higher. '
          'So advise to fill now. Provide maybe: "Hoy está en su máximo mensual y subirá a ~1.715-1.727€ los próximos días; mejor repostar hoy ⛽';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(
        cleaned,
        equals(
          'Hoy está en su máximo mensual y subirá a ~1.715-1.727€ los próximos días; mejor repostar hoy ⛽',
        ),
      );
    });

    test('Thinking tags <think>...</think> are removed', () {
      const rawText = '''
<think>
The user wants advice for station Repsol.
Price is dropping.
Wait until Saturday.
</think>
📉 El precio está bajando en Repsol. Te recomendamos esperar unos días para repostar.
''';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(
        cleaned,
        equals(
          '📉 El precio está bajando en Repsol. Te recomendamos esperar unos días para repostar.',
        ),
      );
    });

    test('Unclosed <think> tag returns empty string to trigger deterministic fallback', () {
      const rawText = '''
<think>
The user wants advice for station Repsol.
Price is dropping.
Wait until Satur''';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(cleaned, isEmpty);
    });

    test('Pure English reasoning with NO Spanish returns empty string', () {
      const rawText =
          'We need to produce advice in Spanish. The user is asking about trend. '
          'Since price is rising, they should fill up today. Advise the user to fill.';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(cleaned, isEmpty);
    });

    test('Unquoted English reasoning preceding Spanish advice is stripped', () {
      const rawText = '''
We need to produce a short advice.
Since the price is rising:
El precio tiende a subir en esta gasolinera. Te conviene repostar hoy para ahorrar antes de la subida. ⛽
''';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(
        cleaned,
        equals(
          'El precio tiende a subir en esta gasolinera. Te conviene repostar hoy para ahorrar antes de la subida. ⛽',
        ),
      );
    });

    test('Mixed English data dump returns empty string for deterministic fallback', () {
      const rawText = '''
Consejo del Copiloto (IA)
→ Estable
Día barato: Jue
Data:
Trend: Stable.
- Volatility: Low (0.016€).
- Cheapest historical day: Thursday (0.7% saving).
- Wait, "Posición relativa... 100% (0% es mínimo, 100% es máximo)". Current price is the highest of the month.
- Prediction for 31/12 is 1.2
''';

      final cleaned = AiCopilotService.cleanReasoningTextForTesting(rawText);
      expect(cleaned, isEmpty);
    });

    test('Disabled copilot emits no messages or fallbacks', () async {
      final service = AiCopilotService();
      service.setCopilotEnabledForTesting(false);
      try {
        const analysis = DetourAnalysis(
          grossSavings: 2.0,
          detourCost: 1.0,
          netSavings: 1.0,
        );
        final messages = <String>[];
        await for (final message in service.getCopilotMessageStream(
          analysis: analysis,
          detourStationName: 'Estación',
          detourPrice: 1.5,
          routePrice: 1.6,
          extraDistanceKm: 2.0,
        )) {
          messages.add(message);
        }
        expect(messages, isEmpty);
      } finally {
        service.setCopilotEnabledForTesting(true);
      }
    });

    test('Reasoning models are identified correctly', () {
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'nvidia/nemotron-3-nano-omni-30b-a3b-reasoning',
        ),
        isTrue,
      );
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'deepseek-ai/deepseek-r1',
        ),
        isTrue,
      );
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'qwen/qwq-32b-preview',
        ),
        isTrue,
      );
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'nvidia/nemotron-3-super-120b-a12b',
        ),
        isFalse,
      );
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'openai/gpt-oss-20b',
        ),
        isFalse,
      );
      expect(
        AiCopilotService.isReasoningModelForTesting(
          'meta/llama-3.3-70b-instruct',
        ),
        isFalse,
      );
    });
  });
}
