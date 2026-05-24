/// AI Copilot service for Gasofa — "LLM as a Formatter" pattern.
///
/// All math (detour profitability) is computed locally and deterministically.
/// The LLM is called **only** to redact a natural-language message from those
/// pre-computed numbers. A strict timeout + static fallback guarantees the app
/// never blocks.
library;

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:http/http.dart' as http;

// ─── Data classes ────────────────────────────────────────────────────────────

/// Result of the deterministic detour-profitability calculation.
class DetourAnalysis {
  /// (routePrice − detourPrice) × liters
  final double grossSavings;

  /// (extraKm × consumption/100) × detourPrice
  final double detourCost;

  /// grossSavings − detourCost
  final double netSavings;

  /// Whether the detour saves money overall.
  bool get isProfitable => netSavings > 0;

  const DetourAnalysis({
    required this.grossSavings,
    required this.detourCost,
    required this.netSavings,
  });

  @override
  String toString() =>
      'DetourAnalysis(gross: ${grossSavings.toStringAsFixed(2)}€, '
      'cost: ${detourCost.toStringAsFixed(2)}€, '
      'net: ${netSavings.toStringAsFixed(2)}€, '
      'profitable: $isProfitable)';
}

// ─── Service ─────────────────────────────────────────────────────────────────

class AiCopilotService {
  // Singleton
  static final AiCopilotService _instance = AiCopilotService._internal();
  factory AiCopilotService() => _instance;
  AiCopilotService._internal();

  // ── Constants ──────────────────────────────────────────────────────────────

  static const _endpoint =
      'https://integrate.api.nvidia.com/v1/chat/completions';

  static const _defaultModel = 'meta/llama-3.1-8b-instruct';

  static const _systemPrompt =
      'Eres el copiloto de Gasofa, una app española de precios de gasolineras. '
      'Redacta un consejo de 1 o 2 frases, breve y útil, avisando al conductor '
      'sobre si merece la pena desviarse a una gasolinera más barata. '
      'Usa un tono cercano y directo. No inventes datos: usa solo los que se te '
      'proporcionan. Responde siempre en español.';

  static const _detailedSystemPrompt =
      'Eres el copiloto de Gasofa. El conductor quiere saber si vale la pena el desvío. '
      'No escribas un informe formal ni largo. Devuelve un análisis MUY VISUAL y SÚPER CONCISO en Markdown. '
      'Usa emojis, frases cortas y viñetas (bullet points). Destaca en negrita los datos clave (ahorro, km extra). '
      'La estructura debe ser: un titular divertido o directo, 3 viñetas al grano con los números, y una conclusión de una sola línea de recomendación final. '
      'Nunca uses palabras como "Asunto", "Objetivo" o "Análisis Detallado".';

  // ── Default vehicle parameters ─────────────────────────────────────────────

  /// Average fuel consumption in L/100 km.
  static const double defaultConsumption = 6.5;

  /// Default refuel volume in litres.
  static const double defaultLiters = 40.0;

  // ── 1. Deterministic calculation ───────────────────────────────────────────

  /// Computes detour profitability using pure math — no side effects.
  ///
  /// * [routePrice]  – price per litre at the station on your current route.
  /// * [detourPrice] – price per litre at the cheaper station off-route.
  /// * [extraDistanceKm] – additional distance (one way) to reach the detour
  ///   station and return to route.
  /// * [consumptionPer100km] – vehicle consumption in L/100 km.
  /// * [litersToRefuel] – how many litres you plan to fill.
  DetourAnalysis calculateDetour({
    required double routePrice,
    required double detourPrice,
    required double extraDistanceKm,
    double consumptionPer100km = defaultConsumption,
    double litersToRefuel = defaultLiters,
  }) {
    final grossSavings = (routePrice - detourPrice) * litersToRefuel;
    final detourCost =
        (extraDistanceKm * consumptionPer100km / 100) * detourPrice;
    final netSavings = grossSavings - detourCost;

    return DetourAnalysis(
      grossSavings: grossSavings,
      detourCost: detourCost,
      netSavings: netSavings,
    );
  }

  // ── 2. AI message with strict fallback ─────────────────────────────────────

  /// Asks the LLM to redact a human-friendly message from pre-computed data.
  ///
  /// If the API fails, times out, or returns an error, a static fallback
  /// string is returned immediately — the app **never** blocks.
  Future<String> getCopilotMessage({
    required DetourAnalysis analysis,
    required String detourStationName,
    required double detourPrice,
    required double routePrice,
    required double extraDistanceKm,
  }) async {
    final userPrompt = _buildUserPrompt(
      analysis: analysis,
      stationName: detourStationName,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: extraDistanceKm,
    );

    final aiResponse = await _fetchAiResponse(
      systemPrompt: _systemPrompt,
      userPrompt: userPrompt,
      maxTokens: 150,
    );

    return aiResponse ??
        _buildFallback(
          analysis: analysis,
          stationName: detourStationName,
        );
  }

  /// Asks the LLM to redact a detailed markdown analysis from pre-computed data.
  Future<String> getCopilotDetailedMessage({
    required DetourAnalysis analysis,
    required String detourStationName,
    required double detourPrice,
    required double routePrice,
    required double extraDistanceKm,
  }) async {
    final userPrompt = _buildUserPrompt(
      analysis: analysis,
      stationName: detourStationName,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: extraDistanceKm,
    );

    final aiResponse = await _fetchAiResponse(
      systemPrompt: _detailedSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 500,
    );

    return aiResponse ??
        _buildDetailedFallback(
          analysis: analysis,
          stationName: detourStationName,
        );
  }

  Future<String?> _fetchAiResponse({
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
  }) async {
    final apiKey = dotenv.env['NVIDIA_NIM'] ?? '';
    if (apiKey.isEmpty) {
      if (kDebugMode) debugPrint('[AiCopilot] No API key found in .env (NVIDIA_NIM)');
      return null;
    }

    final modelConfig = _getModel();
    final models = modelConfig
        .split(',')
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .toList();
    if (models.isEmpty) {
      models.add(_defaultModel);
    }

    final completer = Completer<String?>();
    int activeOrPending = models.length;

    for (int i = 0; i < models.length; i++) {
      if (completer.isCompleted) break;

      final model = models[i];

      // Fire the request without awaiting it here
      Future(() async {
        try {
          final body = jsonEncode({
            'model': model,
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': userPrompt},
            ],
            'max_tokens': maxTokens,
            'temperature': 0.6,
          });

          if (kDebugMode) debugPrint('[AiCopilot] Calling $model via NVIDIA NIM...');

          final response = await http.post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: body,
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body) as Map<String, dynamic>;
            final choices = data['choices'] as List<dynamic>?;
            if (choices != null && choices.isNotEmpty) {
              final message = choices[0]['message']['content'] as String? ?? '';
              final trimmed = message.trim();
              if (trimmed.isNotEmpty) {
                if (kDebugMode) {
                  debugPrint('[AiCopilot] AI response received from $model (${trimmed.length} chars)');
                }
                if (!completer.isCompleted) {
                  completer.complete(trimmed);
                }
                return;
              }
            }
          }
          if (kDebugMode) {
            debugPrint('[AiCopilot] HTTP ${response.statusCode} or empty for $model');
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[AiCopilot] Error for model $model: $e');
          }
        } finally {
          activeOrPending--;
          if (activeOrPending == 0 && !completer.isCompleted) {
            completer.complete(null);
          }
        }
      });

      // If it's not the last model, wait up to 15 seconds before starting the next one.
      if (i < models.length - 1) {
        await Future.any([
          Future.delayed(const Duration(seconds: 15)),
          completer.future, // Unblocks immediately if a response arrives
        ]);
      }
    }

    return completer.future;
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Reads the AI model name from Firebase Remote Config.
  String _getModel() {
    try {
      final model =
          FirebaseRemoteConfig.instance.getString('copilot_ai_model');
      return model.isNotEmpty ? model : _defaultModel;
    } catch (_) {
      return _defaultModel;
    }
  }

  /// Builds the user prompt with all pre-computed data.
  String _buildUserPrompt({
    required DetourAnalysis analysis,
    required String stationName,
    required double detourPrice,
    required double routePrice,
    required double extraDistanceKm,
  }) {
    return 'Datos del análisis:\n'
        '- Gasolinera en ruta: ${routePrice.toStringAsFixed(3)} €/L\n'
        '- Gasolinera alternativa: $stationName a ${detourPrice.toStringAsFixed(3)} €/L\n'
        '- Distancia extra del desvío: ${extraDistanceKm.toStringAsFixed(1)} km\n'
        '- Ahorro bruto: ${analysis.grossSavings.toStringAsFixed(2)} €\n'
        '- Coste del desvío: ${analysis.detourCost.toStringAsFixed(2)} €\n'
        '- Ahorro neto: ${analysis.netSavings.toStringAsFixed(2)} €\n'
        '- ¿Rentable?: ${analysis.isProfitable ? "Sí" : "No"}\n\n'
        'Redacta el consejo basándote estrictamente en estos datos.';
  }

  /// Static fallback message built with string interpolation.
  /// Used when the AI is unavailable for any reason.
  String _buildFallback({
    required DetourAnalysis analysis,
    required String stationName,
  }) {
    if (analysis.isProfitable) {
      return '¡Desvíate a $stationName y ahorra '
          '${analysis.netSavings.toStringAsFixed(2)}€ en tu repostaje!';
    } else {
      return 'El desvío a $stationName no compensa: gastarías '
          '${(-analysis.netSavings).toStringAsFixed(2)}€ más de lo que '
          'ahorrarías.';
    }
  }

  /// Detailed static fallback message in markdown.
  String _buildDetailedFallback({
    required DetourAnalysis analysis,
    required String stationName,
  }) {
    if (analysis.isProfitable) {
      return '### Análisis de Desvío Rentable\n\n'
          '¡Buenas noticias! Desviarse a **$stationName** compensa el esfuerzo.\n\n'
          '- **Ahorro Bruto:** ${analysis.grossSavings.toStringAsFixed(2)}€\n'
          '- **Coste de Desvío:** ${analysis.detourCost.toStringAsFixed(2)}€\n'
          '- **Ahorro Neto:** **${analysis.netSavings.toStringAsFixed(2)}€**\n\n'
          '*Recomendación:* Es una buena oportunidad para ahorrar en este repostaje.';
    } else {
      return '### Análisis de Desvío No Rentable\n\n'
          'Actualmente no merece la pena desviarse a **$stationName**.\n\n'
          '- **Ahorro Bruto:** ${analysis.grossSavings.toStringAsFixed(2)}€\n'
          '- **Coste de Desvío:** ${analysis.detourCost.toStringAsFixed(2)}€\n'
          '- **Pérdida Neta:** **${(-analysis.netSavings).toStringAsFixed(2)}€**\n\n'
          '*Recomendación:* Continúa por tu ruta principal.';
    }
  }
}
