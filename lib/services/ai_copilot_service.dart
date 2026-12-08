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
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../models/refuel_strategy.dart';
import '../models/fuel_type.dart';
import '../services/route_service.dart';
import '../models/user_discount.dart';
import '../models/discount_applier.dart';
import '../services/price_trend_service.dart';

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

  static String get _endpoint {
    final apiKey =
        dotenv.env['NVIDIA_NIM'] ?? const String.fromEnvironment('NVIDIA_NIM');
    if (!kIsWeb && apiKey.isNotEmpty) {
      return 'https://integrate.api.nvidia.com/v1/chat/completions';
    }
    if (kIsWeb) {
      final origin = Uri.base.origin;
      if (origin.contains('gasofa.tech') || origin.contains('pages.dev')) {
        return '$origin/api/copilot';
      }
      return 'https://app.gasofa.tech/api/copilot';
    }
    return 'https://app.gasofa.tech/api/copilot';
  }

  static const _defaultModel = 'nvidia/nemotron-3-super-120b-a12b';

  static const _systemPrompt =
      'Eres el copiloto de Gasofa, una app española de precios de gasolineras. '
      'Redacta un consejo de 1 o 2 frases, breve y útil, avisando al conductor '
      'sobre si merece la pena desviarse a una gasolinera más barata. '
      'Usa un tono cercano y directo. No inventes datos: usa solo los que se te '
      'proporcionan. '
      'IMPORTANTE: Devuelve DIRECTAMENTE el consejo final en español, sin saludos, sin preámbulos, '
      'y sin incluir ningún pensamiento, razonamiento ni texto en inglés.';

  static const _detailedSystemPrompt =
      'Eres el copiloto de Gasofa. El conductor quiere saber la mejor estrategia de repostaje para su viaje. '
      'No escribas un informe formal ni largo. Devuelve un análisis MUY VISUAL y SÚPER CONCISO en Markdown. '
      'Usa emojis, frases cortas y viñetas (bullet points). Destaca en negrita los datos clave (paradas sugeridas, litros a llenar, ahorro). '
      'La estructura debe ser: un titular directo, 3 viñetas al grano con la estrategia de paradas y los números, y una conclusión de una sola línea. '
      'Nunca uses palabras como "Asunto", "Objetivo" o "Análisis Detallado". '
      'IMPORTANTE: Devuelve DIRECTAMENTE el contenido en español, sin ningún pensamiento, razonamiento ni texto en inglés.';

  static const _introSystemPrompt =
      'Eres el copiloto de Gasofa, experto en ahorro de combustible. '
      'Ya hemos calculado la estrategia de paradas óptima. '
      'Escribe un mensaje de introducción MUY CORTO (máximo 2 líneas), dinámico y divertido. '
      'Usa algún emoji y menciona de forma natural alguna de las marcas sugeridas si hay paradas, el coste total o el ahorro. '
      'NO hagas viñetas ni listas. Solo anima al conductor comentando el plan de forma conversacional. '
      'IMPORTANTE: Devuelve DIRECTAMENTE el mensaje en español, sin preámbulos, pensamientos ni texto en inglés.';

  static const _trendSystemPrompt =
      'Eres el copiloto experto en análisis de datos de Gasofa. '
      'El sistema ya ha calculado matemáticamente la tendencia de precios para esta gasolinera usando los últimos 30 días y generado una predicción a 5 días. '
      'Tu objetivo es redactar un consejo MUY CLARO (máximo 2-3 líneas cortas) para el conductor sobre si le conviene repostar hoy o esperar. '
      'Sé súper directo. Menciona los precios previstos si son relevantes para que quede claro. '
      'Usa un tono cercano y amigable. Usa algún emoji que encaje. '
      'No inventes predicciones, básate ESTRICTAMENTE en los datos. '
      'IMPORTANTE: Devuelve DIRECTAMENTE el consejo en español, sin preámbulos, sin pensamientos ni texto en inglés.';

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
    final detourFuelCost =
        (extraDistanceKm * consumptionPer100km / 100) * detourPrice;

    // Time and wear penalty for the deviation (e.g. 0.25€ per extra km)
    final deviationTimePenalty = extraDistanceKm * 0.25;

    final detourCost = detourFuelCost + deviationTimePenalty;
    final netSavings = grossSavings - detourCost;

    return DetourAnalysis(
      grossSavings: grossSavings,
      detourCost: detourCost,
      netSavings: netSavings,
    );
  }

  /// Calculates a multi-stop refuel strategy deterministically.
  RefuelStrategy calculateMultiStopStrategy({
    required double routeDistanceKm,
    required double tankCapacityLiters,
    required double consumptionPer100km,
    required double currentFuelFraction, // 0.1 to 1.0
    required List<StationOnRoute> candidateStations,
    required FuelType fuelType,
    List<UserDiscount> userDiscounts = const [],
    bool isRoundTrip = false,
  }) {
    // 1. Filter out candidate stations with missing prices
    final List<StationOnRoute> baseStations = candidateStations.where((s) {
      final price = DiscountApplier.applyDiscounts(
        s.station,
        s.station.getPrice(fuelType),
        userDiscounts,
      );
      return price != null && price > 0;
    }).toList();

    // 2. Build the topologically sorted list of stations for the journey
    final List<StationOnRoute> sortedStations = [];
    if (isRoundTrip) {
      // Outbound leg (0 to routeDistanceKm)
      for (final s in baseStations) {
        sortedStations.add(
          StationOnRoute(
            station: s.station,
            extraDistanceKm: s.extraDistanceKm,
            distanceFromOriginKm: s.distanceFromOriginKm,
          ),
        );
      }
      // Return leg (routeDistanceKm to 2 * routeDistanceKm)
      for (final s in baseStations) {
        sortedStations.add(
          StationOnRoute(
            station: s.station,
            extraDistanceKm: s.extraDistanceKm,
            distanceFromOriginKm: 2 * routeDistanceKm - s.distanceFromOriginKm,
          ),
        );
      }
    } else {
      for (final s in baseStations) {
        sortedStations.add(s);
      }
    }

    sortedStations.sort(
      (a, b) => a.distanceFromOriginKm.compareTo(b.distanceFromOriginKm),
    );

    final double baselinePrice = candidateStations.isNotEmpty
        ? candidateStations
              .map(
                (s) =>
                    DiscountApplier.applyDiscounts(
                      s.station,
                      s.station.getPrice(fuelType),
                      userDiscounts,
                    ) ??
                    1.6,
              )
              .reduce(max)
        : 1.6;

    final double dpCreditPrice = sortedStations.isNotEmpty
        ? (DiscountApplier.applyDiscounts(
                sortedStations.last.station,
                sortedStations.last.station.getPrice(fuelType),
                userDiscounts,
              ) ??
              sortedStations
                  .map(
                    (s) =>
                        DiscountApplier.applyDiscounts(
                          s.station,
                          s.station.getPrice(fuelType),
                          userDiscounts,
                        ) ??
                        1.6,
                  )
                  .reduce(max))
        : 1.6;

    final double actualTripDistanceKm = isRoundTrip
        ? 2 * routeDistanceKm
        : routeDistanceKm;
    final double step = 0.5;

    // We try to solve with a safety reserve of 15% first.
    // If that fails, we retry with 0% reserve.
    RefuelStrategy? strategy = _tryDpStrategy(
      routeDistanceKm: actualTripDistanceKm,
      tankCapacityLiters: tankCapacityLiters,
      consumptionPer100km: consumptionPer100km,
      currentFuelFraction: currentFuelFraction,
      sortedStations: sortedStations,
      fuelType: fuelType,
      safetyReserveLiters: tankCapacityLiters * 0.15,
      baselinePrice: baselinePrice,
      dpCreditPrice: dpCreditPrice,
      step: step,
      userDiscounts: userDiscounts,
    );

    if (strategy != null) {
      return strategy;
    }

    // Fallback 1: Retry with 0% safety reserve (run it close to empty if stations are sparse)
    strategy = _tryDpStrategy(
      routeDistanceKm: actualTripDistanceKm,
      tankCapacityLiters: tankCapacityLiters,
      consumptionPer100km: consumptionPer100km,
      currentFuelFraction: currentFuelFraction,
      sortedStations: sortedStations,
      fuelType: fuelType,
      safetyReserveLiters: 0.0,
      baselinePrice: baselinePrice,
      dpCreditPrice: dpCreditPrice,
      step: step,
      userDiscounts: userDiscounts,
    );

    if (strategy != null) {
      return strategy;
    }

    // Fallback 2: If physically impossible to reach the destination due to huge gaps,
    // find the furthest station we can reach and return a best-effort strategy to get there.
    return _bestEffortStrategy(
      routeDistanceKm: actualTripDistanceKm,
      tankCapacityLiters: tankCapacityLiters,
      consumptionPer100km: consumptionPer100km,
      currentFuelFraction: currentFuelFraction,
      sortedStations: sortedStations,
      fuelType: fuelType,
      baselinePrice: baselinePrice,
      step: step,
      userDiscounts: userDiscounts,
    );
  }

  RefuelStrategy? _tryDpStrategy({
    required double routeDistanceKm,
    required double tankCapacityLiters,
    required double consumptionPer100km,
    required double currentFuelFraction,
    required List<StationOnRoute> sortedStations,
    required FuelType fuelType,
    required double safetyReserveLiters,
    required double baselinePrice,
    required double dpCreditPrice,
    required double step,
    List<UserDiscount> userDiscounts = const [],
  }) {
    final int numStations = sortedStations.length;
    final List<double> dists = List<double>.filled(numStations + 2, 0.0);
    final List<double> prices = List<double>.filled(numStations + 2, 0.0);

    dists[0] = 0.0;
    prices[0] = 0.0;

    for (int i = 0; i < numStations; i++) {
      dists[i + 1] = sortedStations[i].distanceFromOriginKm;
      prices[i + 1] =
          DiscountApplier.applyDiscounts(
            sortedStations[i].station,
            sortedStations[i].station.getPrice(fuelType),
            userDiscounts,
          ) ??
          0.0;
    }

    dists[numStations + 1] = routeDistanceKm;
    prices[numStations + 1] = 0.0;

    final int maxFuelIdx = (tankCapacityLiters / step).round();

    final double currentVolume = tankCapacityLiters * currentFuelFraction;
    final double actualSafetyReserve = min(safetyReserveLiters, currentVolume);
    final int minFuelIdx = (actualSafetyReserve / step).round().clamp(
      0,
      maxFuelIdx,
    );

    final int startFuelIdx = (currentVolume / step).round().clamp(
      0,
      maxFuelIdx,
    );

    final List<List<_DpState?>> dp = List.generate(
      numStations + 2,
      (_) => List<_DpState?>.filled(maxFuelIdx + 1, null),
    );

    dp[0][startFuelIdx] = const _DpState(0.0, []);
    const double stopPenalty = 3.00; // penalty of 3.00 € per stop

    for (int i = 0; i <= numStations; i++) {
      // 1. Refuel step at i (only if i is a valid gas station)
      if (i > 0 && i <= numStations) {
        final double price = prices[i];
        final StationOnRoute sor = sortedStations[i - 1];

        for (
          int fuelArriveIdx = 0;
          fuelArriveIdx <= maxFuelIdx;
          fuelArriveIdx++
        ) {
          final _DpState? stateArrive = dp[i][fuelArriveIdx];
          if (stateArrive == null) continue;

          for (
            int fuelLeaveIdx = fuelArriveIdx + 1;
            fuelLeaveIdx <= maxFuelIdx;
            fuelLeaveIdx++
          ) {
            final double litersToFill = (fuelLeaveIdx - fuelArriveIdx) * step;
            if (litersToFill < 10.0 && fuelLeaveIdx != maxFuelIdx) continue;

            final double refuelCost = litersToFill * price;

            // Apply time/wear penalty for the extra deviation distance
            final double timePenalty = sor.extraDistanceKm * 0.25;
            final double stepPenalty = stopPenalty + timePenalty;

            final double totalCost =
                stateArrive.cost + refuelCost + stepPenalty;

            final RefuelStop newStop = RefuelStop(
              station: sor.station,
              extraDistanceKm: sor.extraDistanceKm,
              pricePerLiter: price,
              litersToFill: litersToFill,
              cost: refuelCost,
              distanceFromOriginKm: sor.distanceFromOriginKm,
            );

            final List<RefuelStop> newStops = [...stateArrive.stops, newStop];
            final _DpState candidateState = _DpState(totalCost, newStops);

            final _DpState? existing = dp[i][fuelLeaveIdx];
            if (existing == null || candidateState.cost < existing.cost) {
              dp[i][fuelLeaveIdx] = candidateState;
            }
          }
        }
      }

      // 2. Drive step from i to j
      for (
        int fuelLeaveIdx = minFuelIdx;
        fuelLeaveIdx <= maxFuelIdx;
        fuelLeaveIdx++
      ) {
        final _DpState? stateLeave = dp[i][fuelLeaveIdx];
        if (stateLeave == null) continue;

        final double fuelLeave = fuelLeaveIdx * step;

        for (int j = i + 1; j <= numStations + 1; j++) {
          final double extraDistI = (i > 0 && i <= numStations)
              ? sortedStations[i - 1].extraDistanceKm / 2
              : 0.0;
          final double extraDistJ = (j > 0 && j <= numStations)
              ? sortedStations[j - 1].extraDistanceKm / 2
              : 0.0;

          final double dist = (dists[j] - dists[i]) + extraDistI + extraDistJ;
          final double fuelConsumed = dist * consumptionPer100km / 100;

          final double minArrival = j == numStations + 1
              ? 2.0
              : actualSafetyReserve;
          if (fuelLeave < fuelConsumed + minArrival) {
            continue;
          }

          final double fuelArriveJ = fuelLeave - fuelConsumed;
          final int fuelArriveIdxJ = (fuelArriveJ / step).round().clamp(
            0,
            maxFuelIdx,
          );

          final _DpState candidateState = _DpState(
            stateLeave.cost,
            stateLeave.stops,
          );
          final _DpState? existing = dp[j][fuelArriveIdxJ];
          if (existing == null || candidateState.cost < existing.cost) {
            dp[j][fuelArriveIdxJ] = candidateState;
          }
        }
      }
    }

    // Choose the best state at the destination (node numStations + 1)
    // We factor in the credit for the fuel arriving at the destination:
    // netCost = total_purchased_cost - (fuelArrive_destination) * dpCreditPrice
    _DpState? bestState;
    double minNetCost = double.infinity;
    for (int fuelIdx = 0; fuelIdx <= maxFuelIdx; fuelIdx++) {
      final _DpState? state = dp[numStations + 1][fuelIdx];
      if (state == null) continue;

      final double fuelArrive = fuelIdx * step;
      final double netCost = state.cost - (fuelArrive * dpCreditPrice);
      if (netCost < minNetCost) {
        minNetCost = netCost;
        bestState = state;
      }
    }

    if (bestState == null) return null;

    final double totalLiters = bestState.stops
        .map((s) => s.litersToFill)
        .fold(0.0, (a, b) => a + b);
    final double totalCost = bestState.stops
        .map((s) => s.cost)
        .fold(0.0, (a, b) => a + b);
    final double totalSavings = (baselinePrice * totalLiters) - totalCost;

    return RefuelStrategy(
      numberOfStops: bestState.stops.length,
      stops: bestState.stops,
      totalCost: totalCost,
      totalSavings: max(0.0, totalSavings),
      isProfitable: true,
    );
  }

  RefuelStrategy _bestEffortStrategy({
    required double routeDistanceKm,
    required double tankCapacityLiters,
    required double consumptionPer100km,
    required double currentFuelFraction,
    required List<StationOnRoute> sortedStations,
    required FuelType fuelType,
    required double baselinePrice,
    required double step,
    List<UserDiscount> userDiscounts = const [],
  }) {
    final int numStations = sortedStations.length;
    final List<double> dists = List<double>.filled(numStations + 2, 0.0);
    final List<double> prices = List<double>.filled(numStations + 2, 0.0);

    dists[0] = 0.0;
    prices[0] = 0.0;

    for (int i = 0; i < numStations; i++) {
      dists[i + 1] = sortedStations[i].distanceFromOriginKm;
      prices[i + 1] =
          DiscountApplier.applyDiscounts(
            sortedStations[i].station,
            sortedStations[i].station.getPrice(fuelType),
            userDiscounts,
          ) ??
          0.0;
    }

    dists[numStations + 1] = routeDistanceKm;
    prices[numStations + 1] = 0.0;

    final int maxFuelIdx = (tankCapacityLiters / step).round();

    final double currentVolume = tankCapacityLiters * currentFuelFraction;
    final int startFuelIdx = (currentVolume / step).round().clamp(
      0,
      maxFuelIdx,
    );

    final List<List<_DpState?>> dp = List.generate(
      numStations + 2,
      (_) => List<_DpState?>.filled(maxFuelIdx + 1, null),
    );

    dp[0][startFuelIdx] = const _DpState(0.0, []);
    const double stopPenalty = 1.50;

    for (int i = 0; i <= numStations; i++) {
      // 1. Refuel step at i
      if (i > 0 && i <= numStations) {
        final double price = prices[i];
        final StationOnRoute sor = sortedStations[i - 1];

        for (
          int fuelArriveIdx = 0;
          fuelArriveIdx <= maxFuelIdx;
          fuelArriveIdx++
        ) {
          final _DpState? stateArrive = dp[i][fuelArriveIdx];
          if (stateArrive == null) continue;

          for (
            int fuelLeaveIdx = fuelArriveIdx + 1;
            fuelLeaveIdx <= maxFuelIdx;
            fuelLeaveIdx++
          ) {
            final double litersToFill = (fuelLeaveIdx - fuelArriveIdx) * step;
            final double refuelCost = litersToFill * price;
            final double totalCost =
                stateArrive.cost + refuelCost + stopPenalty;

            final RefuelStop newStop = RefuelStop(
              station: sor.station,
              extraDistanceKm: sor.extraDistanceKm,
              pricePerLiter: price,
              litersToFill: litersToFill,
              cost: refuelCost,
              distanceFromOriginKm: sor.distanceFromOriginKm,
            );

            final List<RefuelStop> newStops = [...stateArrive.stops, newStop];
            final _DpState candidateState = _DpState(totalCost, newStops);

            final _DpState? existing = dp[i][fuelLeaveIdx];
            if (existing == null || candidateState.cost < existing.cost) {
              dp[i][fuelLeaveIdx] = candidateState;
            }
          }
        }
      }

      // 2. Drive step from i to j
      for (int fuelLeaveIdx = 0; fuelLeaveIdx <= maxFuelIdx; fuelLeaveIdx++) {
        final _DpState? stateLeave = dp[i][fuelLeaveIdx];
        if (stateLeave == null) continue;

        final double fuelLeave = fuelLeaveIdx * step;

        for (int j = i + 1; j <= numStations + 1; j++) {
          final double dist = dists[j] - dists[i];
          final double fuelConsumed = dist * consumptionPer100km / 100;

          final double minArrival = j == numStations + 1 ? 2.0 : 0.0;
          if (fuelLeave < fuelConsumed + minArrival) {
            continue;
          }

          final double fuelArriveJ = fuelLeave - fuelConsumed;
          final int fuelArriveIdxJ = (fuelArriveJ / step).round().clamp(
            0,
            maxFuelIdx,
          );

          final _DpState candidateState = _DpState(
            stateLeave.cost,
            stateLeave.stops,
          );
          final _DpState? existing = dp[j][fuelArriveIdxJ];
          if (existing == null || candidateState.cost < existing.cost) {
            dp[j][fuelArriveIdxJ] = candidateState;
          }
        }
      }
    }

    // Find the furthest reachable node backwards from numStations down to 1
    for (int i = numStations; i >= 1; i--) {
      _DpState? bestState;
      for (int fuelIdx = 0; fuelIdx <= maxFuelIdx; fuelIdx++) {
        final _DpState? state = dp[i][fuelIdx];
        if (state == null) continue;
        if (bestState == null || state.cost < bestState.cost) {
          bestState = state;
        }
      }
      if (bestState != null) {
        final double totalLiters = bestState.stops
            .map((s) => s.litersToFill)
            .fold(0.0, (a, b) => a + b);
        final double totalCost = bestState.stops
            .map((s) => s.cost)
            .fold(0.0, (a, b) => a + b);
        final double totalSavings = (baselinePrice * totalLiters) - totalCost;

        return RefuelStrategy(
          numberOfStops: bestState.stops.length,
          stops: bestState.stops,
          totalCost: totalCost,
          totalSavings: max(0.0, totalSavings),
          isProfitable: false,
        );
      }
    }

    return const RefuelStrategy(
      numberOfStops: 0,
      stops: [],
      totalCost: 0.0,
      totalSavings: 0.0,
      isProfitable: false,
    );
  }

  // ── 2. AI message with strict fallback ─────────────────────────────────────

  /// Asks the LLM to redact a human-friendly message from pre-computed data.
  ///
  /// If the API fails, times out, or returns an error, a static fallback
  /// string is returned immediately — the app **never** blocks.
  Stream<String> getCopilotMessageStream({
    required DetourAnalysis analysis,
    required String detourStationName,
    required double detourPrice,
    required double routePrice,
    required double extraDistanceKm,
  }) async* {
    final userPrompt = _buildUserPrompt(
      analysis: analysis,
      stationName: detourStationName,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: extraDistanceKm,
    );

    final stream = _fetchAiResponseStream(
      systemPrompt: _systemPrompt,
      userPrompt: userPrompt,
      maxTokens: 300,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      if (chunk.trim().isNotEmpty) {
        hasData = true;
        yield chunk;
      }
    }
    if (!hasData) {
      yield _buildFallback(analysis: analysis, stationName: detourStationName);
    }
  }

  Stream<String> getCopilotDetailedMessageStream({
    required DetourAnalysis analysis,
    required String detourStationName,
    required double detourPrice,
    required double routePrice,
    required double extraDistanceKm,
  }) async* {
    final userPrompt = _buildUserPrompt(
      analysis: analysis,
      stationName: detourStationName,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: extraDistanceKm,
    );

    final stream = _fetchAiResponseStream(
      systemPrompt: _detailedSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 500,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      if (chunk.trim().isNotEmpty) {
        hasData = true;
        yield chunk;
      }
    }
    if (!hasData) {
      yield _buildDetailedFallback(
        analysis: analysis,
        stationName: detourStationName,
      );
    }
  }

  /// Asks the LLM to redact a detailed markdown analysis for the multi-stop strategy.
  Stream<String> getMultiStopCopilotMessageStream({
    required RefuelStrategy strategy,
  }) async* {
    final userPrompt = _buildMultiStopUserPrompt(strategy: strategy);

    final stream = _fetchAiResponseStream(
      systemPrompt: _detailedSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 500,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      if (chunk.trim().isNotEmpty) {
        hasData = true;
        yield chunk;
      }
    }
    if (!hasData) {
      yield _buildMultiStopFallback(strategy: strategy);
    }
  }

  /// Asks the LLM for a short, dynamic intro for the multi-stop strategy (used with UI Cards).
  Stream<String> getMultiStopIntroMessageStream({
    required RefuelStrategy strategy,
    bool isRoundTrip = false,
  }) async* {
    if (!strategy.isProfitable) {
      yield 'Lo sentimos, no hay suficientes gasolineras en nuestra base de datos para planificar este viaje completo, o tu autonomía es insuficiente. Mostramos la cobertura disponible.';
      return;
    }
    final stopsInfo = strategy.stops.map((s) => s.station.name).join(', ');

    final userPrompt =
        'Datos de la estrategia calculada:\n'
        '- Tipo de trayecto: ${isRoundTrip ? "Ida y vuelta (vuelta en sentido inverso por el mismo camino)" : "Solo ida"}\n'
        '- Paradas: ${strategy.numberOfStops} en $stopsInfo\n'
        '- Coste total: ${strategy.totalCost.toStringAsFixed(2)} €\n'
        '- Ahorro total: ${strategy.totalSavings.toStringAsFixed(2)} €\n'
        'Devuelve ÚNICAMENTE el mensaje introductorio en español (sin preámbulo ni razonamiento):';

    final stream = _fetchAiResponseStream(
      systemPrompt: _introSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 250,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      if (chunk.trim().isNotEmpty) {
        hasData = true;
        yield chunk;
      }
    }
    if (!hasData) {
      yield strategy.numberOfStops == 0
          ? '¡Tienes combustible de sobra! Disfruta del viaje.'
          : '¡Hemos encontrado la mejor estrategia para que ahorres al máximo en este viaje! 🚀';
    }
  }

  /// Asks the LLM to redact a trend prediction message based on pre-calculated math.
  Stream<String> getTrendPredictionMessageStream({
    required PriceTrendMetrics metrics,
    required String stationName,
    required FuelType fuelType,
  }) async* {
    final String dayName = _getDayName(metrics.bestDayOfWeek);
    final String directionText = metrics.trendDirection == 'up'
        ? 'El precio está subiendo (tendencia de ${metrics.shortTermSlope.toStringAsFixed(4)}€/día).'
        : metrics.trendDirection == 'down'
        ? 'El precio está bajando (tendencia de ${metrics.shortTermSlope.toStringAsFixed(4)}€/día).'
        : 'El precio se mantiene estable.';

    String forecastText = '';
    if (metrics.forecast != null && metrics.forecast!.isNotEmpty) {
      forecastText = '- Predicción a 5 días (estimada):\n';
      for (final p in metrics.forecast!) {
        forecastText +=
            '  · ${p.date.day}/${p.date.month}: ${p.price.toStringAsFixed(3)}€\n';
      }
    }

    final String userPrompt =
        'Datos analizados para la gasolinera $stationName (${fuelType.name}):\n'
        '- Dirección de la tendencia: $directionText\n'
        '- Volatilidad (Desviación estándar): ${metrics.standardDeviation.toStringAsFixed(3)}€\n'
        '- Posición relativa del precio actual respecto al mes: ${(metrics.currentPercentile * 100).toStringAsFixed(1)}% (0% es mínimo, 100% es máximo).\n'
        '- Día más barato histórico: $dayName (ahorro medio del ${metrics.maxWeeklySavingsPercent.toStringAsFixed(1)}%).\n'
        '$forecastText\n'
        'Basándote solo en esto, ¿debería repostar hoy o esperar? '
        'Devuelve ÚNICAMENTE el consejo final en español (sin preámbulo ni razonamiento):';

    final stream = _fetchAiResponseStream(
      systemPrompt: _trendSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 300,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      if (chunk.trim().isNotEmpty) {
        hasData = true;
        yield chunk;
      }
    }
    if (!hasData) {
      yield _buildTrendFallback(metrics: metrics, dayName: dayName);
    }
  }

  String _getDayName(int weekday) {
    const days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    if (weekday >= 1 && weekday <= 7) return days[weekday - 1];
    return 'Desconocido';
  }

  String _buildTrendFallback({
    required PriceTrendMetrics metrics,
    required String dayName,
  }) {
    if (metrics.trendDirection == 'up') {
      return '📈 El precio tiende a subir. Si necesitas repostar, mejor hazlo cuanto antes. Históricamente, los $dayName suelen ser más baratos aquí.';
    } else if (metrics.trendDirection == 'down') {
      return '📉 El precio está bajando. Si no te corre prisa, quizás te interese esperar un poco más.';
    } else {
      return '⚖️ Los precios parecen estables últimamente. Como curiosidad, los $dayName suelen ser el mejor día para repostar en esta estación.';
    }
  }

  static const _historyDbUrl =
      'https://raw.githubusercontent.com/MauroDruwel/NIMStats/refs/heads/main/history.db';

  Stream<String> _fetchAiResponseStream({
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
  }) async* {
    final apiKey =
        dotenv.env['NVIDIA_NIM'] ?? const String.fromEnvironment('NVIDIA_NIM');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
    }

    // 1. Get top models from NIMStats history.db
    final List<String> speedModels = await _fetchSpeedModels();
    final List<String> topModels = [];

    for (final m in speedModels) {
      if (!_isReasoningModel(m) && !topModels.contains(m)) {
        topModels.add(m);
      }
      if (topModels.length >= 5) break;
    }

    if (topModels.isEmpty) {
      topModels.add(_defaultModel);
    }

    if (kDebugMode) {
      debugPrint(
        '[AiCopilot] Stagger-racing top ${topModels.length} models: $topModels',
      );
    }

    final completer = Completer<String>();

    void launchModel(String model) {
      _callSingleModel(
            model: model,
            headers: headers,
            systemPrompt: systemPrompt,
            userPrompt: userPrompt,
            maxTokens: maxTokens,
          )
          .then((result) {
            if (result != null && result.isNotEmpty && !completer.isCompleted) {
              if (kDebugMode) {
                debugPrint(
                  '[AiCopilot] Fastest response received from model: $model!',
                );
              }
              completer.complete(result);
            }
          })
          .catchError((e) {
            if (kDebugMode) {
              debugPrint('[AiCopilot] Error from model $model: $e');
            }
          });
    }

    // 2. Staggered launches: launch next model after 8s if previous hasn't responded, without cancelling previous calls
    for (int i = 0; i < topModels.length; i++) {
      if (completer.isCompleted) break;

      final model = topModels[i];
      launchModel(model);

      if (i < topModels.length - 1) {
        // Wait up to 8 seconds for any active model to complete
        final resInTime = await completer.future.timeout(
          const Duration(seconds: 8),
          onTimeout: () => '',
        );
        if (resInTime.isNotEmpty || completer.isCompleted) {
          break;
        }
        if (kDebugMode) {
          debugPrint(
            '[AiCopilot] Model $model did not respond in 8s. Staggering next model (${topModels[i + 1]}) in parallel without cancelling...',
          );
        }
      }
    }

    // 3. Wait for the fastest response to arrive
    try {
      final String finalResult = await completer.future.timeout(
        const Duration(seconds: 15),
      );
      if (finalResult.isNotEmpty) {
        yield finalResult;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AiCopilot] Staggered model race timed out or failed: $e');
      }
    }
  }

  /// Calls a single NIM model (streaming first, then non-streaming fallback) and returns the completed text.
  Future<String?> _callSingleModel({
    required String model,
    required Map<String, String> headers,
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('[AiCopilot] Launching $model via endpoint ($_endpoint)...');
      }

      // 1. Try streaming request
      final request = http.Request('POST', Uri.parse(_endpoint));
      request.headers.addAll(headers);
      request.body = jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userPrompt},
        ],
        'max_tokens': maxTokens,
        'temperature': 0.6,
        'stream': true,
      });

      final client = http.Client();
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        String accumulated = '';
        bool receivedData = false;
        await for (final line
            in response.stream
                .transform(utf8.decoder)
                .transform(const LineSplitter())) {
          if (line.startsWith('data: ') && line != 'data: [DONE]') {
            final dataStr = line.substring(6);
            try {
              final data = jsonDecode(dataStr);
              final choices = data['choices'] as List<dynamic>?;
              if (choices != null && choices.isNotEmpty) {
                final delta = choices[0]['delta'] as Map<String, dynamic>?;
                if (delta != null && delta.containsKey('content')) {
                  accumulated += delta['content'] as String;
                  receivedData = true;
                }
              }
            } catch (_) {
              // ignore partial JSON parse errors
            }
          }
        }
        if (receivedData && accumulated.trim().isNotEmpty) {
          final cleaned = _cleanReasoningText(accumulated);
          if (cleaned.isNotEmpty) return cleaned;
        }
      }

      // 2. Fallback to standard non-streaming POST
      final res = await http
          .post(
            Uri.parse(_endpoint),
            headers: headers,
            body: jsonEncode({
              'model': model,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              'max_tokens': maxTokens,
              'temperature': 0.6,
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final choices = data['choices'] as List<dynamic>?;
        if (choices != null && choices.isNotEmpty) {
          final message = choices[0]['message'] as Map<String, dynamic>?;
          final content = message?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            final cleaned = _cleanReasoningText(content);
            if (cleaned.isNotEmpty) return cleaned;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AiCopilot] Error for model $model: $e');
      }
    }
    return null;
  }

  @visibleForTesting
  static String cleanReasoningTextForTesting(String text) =>
      _cleanReasoningText(text);

  @visibleForTesting
  static bool isReasoningModelForTesting(String modelName) =>
      _isReasoningModel(modelName);

  /// Returns true if the model name indicates it is a reasoning/thinking model.
  static bool _isReasoningModel(String modelName) {
    final lower = modelName.toLowerCase();
    return lower.contains('reasoning') ||
        lower.contains('-r1') ||
        lower.contains('/r1') ||
        lower.contains('deepseek-r1') ||
        lower.contains('qwq') ||
        lower.contains('thinking') ||
        lower.contains('thought');
  }

  /// Checks whether a text contains indicators of Spanish language content.
  static bool _containsSpanishIndicators(String text) {
    // 1. Check for Spanish accented characters or inverted punctuation
    if (RegExp(r'[áéíóúÁÉÍÓÚñÑ¿¡]').hasMatch(text)) return true;

    // 2. Check for characteristic Spanish words
    final spanishWords = RegExp(
      r'\b(hoy|precio|precios|repostar|gasolinera|gasolina|diésel|diesel|esperar|conviene|mejor|subir|subirá|sube|bajar|bajará|baja|ahorro|ahorrar|semana|días|euros?|céntimos?|tendencia|estable|máximo|mínimo|viaje|parada|paradas|litros?|desvío|ruta|depósito|llenar|repostaje|autonomía)\b',
      caseSensitive: false,
    );
    return spanishWords.hasMatch(text);
  }

  /// Checks whether a text is predominantly English reasoning / Chain-of-Thought.
  static bool _isEnglishReasoning(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    final hasSpanish = _containsSpanishIndicators(trimmed);

    // Direct reasoning prefixes (if without Spanish content)
    final cotPrefixes = RegExp(
      r'^(?:We need|The |Provide |Must be|Let\x27?s |Ensure |So |Provide maybe|Let us|We should|In this case|The prediction|Thinking|Thought|Since |Mention |Not given|Draft:?|Output:?|Result:?|Note:?|Plan:?|I will|I should|I need)',
      caseSensitive: false,
    );
    if (cotPrefixes.hasMatch(trimmed) && !hasSpanish) return true;

    // Count English reasoning words vs Spanish indicators
    final englishWords = RegExp(
      r'\b(the|we|need|to|produce|advice|short|lines|clear|direct|mention|predicted|prices|relevant|emojis|english|reasoning|must|be|only|final|answer|since|rising|decrease|drop|dropping|increase|better|fill|today|current|not|given|relative|position|meaning|month|high|now|will|go|higher|advise|draft|output|result|is|are|in|for|and|of)\b',
      caseSensitive: false,
    );
    final englishMatches = englishWords.allMatches(trimmed).length;

    if (englishMatches >= 2 && !hasSpanish) return true;

    return false;
  }

  /// Sanitizes model responses by stripping reasoning / Chain-of-Thought (CoT) English metadata.
  /// If the output is purely English reasoning and cannot be sanitized to valid Spanish advice,
  /// returns empty string so the caller triggers deterministic Spanish fallback.
  static String _cleanReasoningText(String rawText) {
    String text = rawText.trim();
    if (text.isEmpty) return '';

    // 1. Remove complete <think>...</think> or <thought>...</thought> tags
    text = text
        .replaceAll(
          RegExp(r'<think>.*?</think>', dotAll: true, caseSensitive: false),
          '',
        )
        .trim();
    text = text
        .replaceAll(
          RegExp(r'<thought>.*?</thought>', dotAll: true, caseSensitive: false),
          '',
        )
        .trim();
    text = text
        .replaceAll(
          RegExp(r'\[THINK\].*?\[/THINK\]', dotAll: true, caseSensitive: false),
          '',
        )
        .trim();
    text = text
        .replaceAll(
          RegExp(
            r'\[THOUGHT\].*?\[/THOUGHT\]',
            dotAll: true,
            caseSensitive: false,
          ),
          '',
        )
        .trim();

    // 1b. Handle unclosed <think> or <thought> tags (truncated generation)
    final unclosedThinkIdx = text.toLowerCase().indexOf('<think>');
    if (unclosedThinkIdx != -1) {
      if (unclosedThinkIdx < 30) {
        return '';
      }
      text = text.substring(0, unclosedThinkIdx).trim();
    }
    final unclosedThoughtIdx = text.toLowerCase().indexOf('<thought>');
    if (unclosedThoughtIdx != -1) {
      if (unclosedThoughtIdx < 30) {
        return '';
      }
      text = text.substring(0, unclosedThoughtIdx).trim();
    }

    if (text.isEmpty) return '';

    // 2. Extract quoted Spanish recommendation if the model outputs English CoT like:
    //    Provide maybe: "Hoy está en su máximo..." or Let's do: "..." or Consejo: "..."
    // Note: The closing quote might be absent due to max_tokens cutoff!
    final leadInPattern = RegExp(
      r'(?:(?:Let\x27?s\s+(?:do|craft|write|say|provide|output|suggest))|(?:Provide\s+maybe)|(?:Respuesta)|(?:Consejo)|(?:Recomendaci[oó]n)|(?:Advice)|(?:Result)|(?:Output)|(?:Draft)|(?:In\s+Spanish)|(?:Final\s+answer))\s*:?\s*["«]([^"»\n]+(?:["»]|$)|[^"»]+(?:["»]|$))',
      caseSensitive: false,
    );
    final leadInMatch = leadInPattern.firstMatch(text);
    if (leadInMatch != null && leadInMatch.group(1) != null) {
      String candidate = leadInMatch.group(1)!.trim();
      if (candidate.endsWith('"') || candidate.endsWith('»')) {
        candidate = candidate.substring(0, candidate.length - 1).trim();
      }
      if (candidate.length > 10 && _containsSpanishIndicators(candidate)) {
        return candidate;
      }
    }

    // 2b. Check for any quoted Spanish block following a colon
    final genericQuotePattern = RegExp(
      r'[:]\s*["«]([^"»]+)(?:["»]|$)',
      caseSensitive: false,
    );
    for (final match in genericQuotePattern.allMatches(text)) {
      String candidate = match.group(1)!.trim();
      if (candidate.endsWith('"') || candidate.endsWith('»')) {
        candidate = candidate.substring(0, candidate.length - 1).trim();
      }
      if (candidate.length > 10 && _containsSpanishIndicators(candidate)) {
        return candidate;
      }
    }

    // 3. Remove markdown headers like **Thinking Process:** or Thinking Process: ...
    text = text
        .replaceAll(
          RegExp(r'\*?\*?Thinking\s*Process\*?\*?:?', caseSensitive: false),
          '',
        )
        .trim();

    // 4. Strip lines that are English reasoning
    final lines = text.split('\n');
    final List<String> keptLines = [];
    bool foundSpanish = false;

    for (final l in lines) {
      final trimmed = l.trim();
      if (trimmed.isEmpty) continue;

      if (_isEnglishReasoning(trimmed) && !foundSpanish) {
        continue;
      }

      if (_containsSpanishIndicators(trimmed)) {
        foundSpanish = true;
      }

      final labelMatch = RegExp(
        r'^\*?\*?(?:Consejo|Recomendaci[oó]n|Respuesta)\*?\*?:\s*(.+)$',
        caseSensitive: false,
      ).firstMatch(trimmed);
      if (labelMatch != null && labelMatch.group(1) != null) {
        keptLines.add(labelMatch.group(1)!.trim());
        foundSpanish = true;
        continue;
      }

      keptLines.add(trimmed);
    }

    String result = keptLines.join('\n').trim();

    // If result was a single paragraph containing English reasoning followed by Spanish:
    if (result.isNotEmpty && _isEnglishReasoning(result)) {
      final spanishStartMatch = RegExp(
        r'(?:(?:Hoy|El\s+precio|Los\s+precios|Te\s+recomiendo|Recomiendo|Es\s+mejor|Si\s+necesitas|La\s+gasolinera|En\s+esta|📉|📈|⚖️|⛽|🚗)\s+[^\.\n]+.*$)',
        caseSensitive: false,
      ).firstMatch(result);

      if (spanishStartMatch != null) {
        result = spanishStartMatch.group(0)!.trim();
      }
    }

    // Strip wrapping quotes if the whole text is in quotes
    if (result.startsWith('"') && result.endsWith('"') && result.length > 2) {
      result = result.substring(1, result.length - 1).trim();
    } else if (result.startsWith('«') &&
        result.endsWith('»') &&
        result.length > 2) {
      result = result.substring(1, result.length - 1).trim();
    }

    // 5. Strict validation: If the result is still reasoning or has NO Spanish indicators,
    // NEVER return rawText. Return empty string so caller uses deterministic fallback.
    if (result.isEmpty ||
        _isEnglishReasoning(result) ||
        !_containsSpanishIndicators(result)) {
      return '';
    }

    return result;
  }

  static const List<String> _topResponseSpeedModels = [
    'nvidia/nemotron-3-super-120b-a12b',
    'openai/gpt-oss-20b',
    'nvidia/nemotron-3.5-lightning-30b-a3b',
    'z-ai/glm-5.3-flash',
    'google/gemma-4-31b-it',
    'meta/llama-3.3-70b-instruct',
    'meta/llama-3.2-90b-vision-instruct',
  ];

  /// Fetches model names from NIMStats history.db, cached hourly in SharedPreferences.
  Future<List<String>> _fetchSpeedModels() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().toUtc();
      final hourKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}-${now.hour.toString().padLeft(2, '0')}';

      final cachedHour = prefs.getString('copilot_fastest_models_hour');
      final cachedModelsJson = prefs.getString('copilot_fastest_models_list');

      if (cachedHour == hourKey &&
          cachedModelsJson != null &&
          cachedModelsJson.isNotEmpty) {
        final List<dynamic> list = jsonDecode(cachedModelsJson);
        final List<String> cachedList = list
            .cast<String>()
            .where((m) => !_isReasoningModel(m))
            .toList();
        if (cachedList.isNotEmpty) {
          if (kDebugMode) {
            debugPrint(
              '[AiCopilot] Using hourly cached fastest model(s) for $hourKey: $cachedList',
            );
          }
          return cachedList;
        }
      }

      // Hourly cache miss or expired: fetch history.db over HTTP (timeout 15s)
      if (kDebugMode) {
        debugPrint(
          '[AiCopilot] Fetching NIMStats history.db for hour $hourKey...',
        );
      }

      final response = await http
          .get(Uri.parse(_historyDbUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<String> parsedModels = _parseFastestModelsFromSqlite(
          response.bodyBytes,
        ).where((m) => !_isReasoningModel(m)).toList();

        final List<String> orderedModels = [];

        // 1. Order models according to response-speed benchmark rank
        for (final bm in _topResponseSpeedModels) {
          if (_isReasoningModel(bm)) continue;
          final match = parsedModels.firstWhere(
            (m) => m == bm || m.endsWith(bm) || bm.endsWith(m),
            orElse: () => '',
          );
          if (match.isNotEmpty && !orderedModels.contains(match)) {
            orderedModels.add(match);
          }
        }

        // 2. Add remaining parsed models (excluding reasoning models)
        for (final m in parsedModels) {
          if (!_isReasoningModel(m) && !orderedModels.contains(m)) {
            orderedModels.add(m);
          }
        }

        final List<String> finalModels = orderedModels.isNotEmpty
            ? orderedModels
            : _topResponseSpeedModels
                  .where((m) => !_isReasoningModel(m))
                  .toList();

        if (finalModels.isNotEmpty) {
          if (kDebugMode) {
            debugPrint(
              '[AiCopilot] Parsed ${finalModels.length} fastest response model(s) from history.db for $hourKey: $finalModels',
            );
          }
          await prefs.setString('copilot_fastest_models_hour', hourKey);
          await prefs.setString(
            'copilot_fastest_models_list',
            jsonEncode(finalModels),
          );
          return finalModels;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[AiCopilot] Failed to fetch/parse history.db: $e. Falling back to response speed benchmark list...',
        );
      }
    }

    return _topResponseSpeedModels.where((m) => !_isReasoningModel(m)).toList();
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
        'Devuelve ÚNICAMENTE el consejo final en español (sin preámbulo ni razonamiento):';
  }

  String _buildMultiStopUserPrompt({required RefuelStrategy strategy}) {
    if (strategy.numberOfStops == 0) {
      return 'Datos de la estrategia:\n'
          '- No necesitas repostar para llegar al destino. Tienes suficiente autonomía.\n'
          'Redacta el consejo indicando que puede hacer el viaje sin parar a repostar.';
    }

    String prompt =
        'Datos de la estrategia:\n'
        '- Paradas necesarias: ${strategy.numberOfStops}\n'
        '- Coste total del repostaje: ${strategy.totalCost.toStringAsFixed(2)} €\n'
        '- Ahorro respecto al precio medio: ${strategy.totalSavings.toStringAsFixed(2)} €\n\n'
        'Paradas:\n';

    for (int i = 0; i < strategy.stops.length; i++) {
      final stop = strategy.stops[i];
      prompt +=
          '${i + 1}. ${stop.station.name} (a ${stop.distanceFromOriginKm.toStringAsFixed(0)} km). '
          'Precio: ${stop.pricePerLiter.toStringAsFixed(3)} €/L. '
          'Llenar: ${stop.litersToFill.toStringAsFixed(1)} Litros.\n';
    }

    prompt += '\nRedacta el consejo basándote estrictamente en estos datos.';
    return prompt;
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

  String _buildMultiStopFallback({required RefuelStrategy strategy}) {
    if (strategy.numberOfStops == 0) {
      return '### Viaje Directo\n\n'
          '¡Tienes combustible de sobra para llegar al destino sin parar!\n';
    }

    String fallback =
        '### Estrategia de Repostaje Óptima\n\n'
        '- **Coste Total:** ${strategy.totalCost.toStringAsFixed(2)}€\n'
        '- **Ahorro Estimado:** ${strategy.totalSavings.toStringAsFixed(2)}€\n\n'
        '**Paradas Sugeridas:**\n';

    for (final stop in strategy.stops) {
      fallback +=
          '- **${stop.station.name}** (a ${stop.distanceFromOriginKm.toStringAsFixed(0)} km)\n'
          '  Llena ${stop.litersToFill.toStringAsFixed(1)}L a ${stop.pricePerLiter.toStringAsFixed(3)}€/L.\n';
    }

    return fallback;
  }
}

class _DpState {
  final double cost;
  final List<RefuelStop> stops;
  const _DpState(this.cost, this.stops);
}

// ─── Pure Dart SQLite Parser for NIMStats history.db ─────────────────────────

class _NimParsedRecord {
  final int rowId;
  final List<dynamic> values;
  _NimParsedRecord(this.rowId, this.values);
}

class _NimRunRecord {
  final int runId;
  final String timestamp;
  final int fastestModelId;
  final int fastestTime;
  _NimRunRecord({
    required this.runId,
    required this.timestamp,
    required this.fastestModelId,
    required this.fastestTime,
  });
}

class _NimVarint {
  final int value;
  final int nextOffset;
  _NimVarint(this.value, this.nextOffset);
}

_NimVarint _readNimVarint(Uint8List data, int offset) {
  int res = 0;
  for (int i = 0; i < 9; i++) {
    if (offset + i >= data.length) {
      return _NimVarint(res, offset + i);
    }
    final int b = data[offset + i];
    if (i == 8) {
      res = (res << 8) | b;
      return _NimVarint(res, offset + 9);
    }
    res = (res << 7) | (b & 0x7F);
    if ((b & 0x80) == 0) {
      return _NimVarint(res, offset + i + 1);
    }
  }
  return _NimVarint(res, offset + 9);
}

_NimParsedRecord? _parseNimRecord(Uint8List data, int offset) {
  int curr = offset;
  final payloadVar = _readNimVarint(data, curr);
  curr = payloadVar.nextOffset;

  final rowIdVar = _readNimVarint(data, curr);
  final int rowId = rowIdVar.value;
  curr = rowIdVar.nextOffset;

  final int recordStart = curr;

  final hdrSizeVar = _readNimVarint(data, curr);
  final int hdrSize = hdrSizeVar.value;
  curr = hdrSizeVar.nextOffset;

  final List<int> serialTypes = [];
  while (curr < recordStart + hdrSize && curr < data.length) {
    final stVar = _readNimVarint(data, curr);
    serialTypes.add(stVar.value);
    curr = stVar.nextOffset;
  }

  curr = recordStart + hdrSize;
  final List<dynamic> values = [];

  for (final st in serialTypes) {
    if (curr > data.length) break;
    if (st == 0) {
      values.add(null);
    } else if (st == 1) {
      values.add(data[curr] > 127 ? data[curr] - 256 : data[curr]);
      curr += 1;
    } else if (st == 2) {
      final bd = ByteData.sublistView(data, curr, curr + 2);
      values.add(bd.getInt16(0));
      curr += 2;
    } else if (st == 3) {
      int v = (data[curr] << 16) | (data[curr + 1] << 8) | data[curr + 2];
      if (v & 0x800000 != 0) v |= 0xFF000000;
      values.add(v);
      curr += 3;
    } else if (st == 4) {
      final bd = ByteData.sublistView(data, curr, curr + 4);
      values.add(bd.getInt32(0));
      curr += 4;
    } else if (st == 5) {
      int v = 0;
      for (int b = 0; b < 6; b++) {
        v = (v << 8) | data[curr + b];
      }
      if (v & 0x800000000000 != 0) v |= 0xFFFF000000000000;
      values.add(v);
      curr += 6;
    } else if (st == 6) {
      final bd = ByteData.sublistView(data, curr, curr + 8);
      values.add(bd.getInt64(0));
      curr += 8;
    } else if (st == 7) {
      final bd = ByteData.sublistView(data, curr, curr + 8);
      values.add(bd.getFloat64(0));
      curr += 8;
    } else if (st == 8) {
      values.add(0);
    } else if (st == 9) {
      values.add(1);
    } else if (st >= 12 && st % 2 == 0) {
      final int len = (st - 12) ~/ 2;
      curr += len;
      values.add(null);
    } else if (st >= 13 && st % 2 == 1) {
      final int len = (st - 13) ~/ 2;
      if (curr + len <= data.length) {
        final strBytes = data.sublist(curr, curr + len);
        values.add(utf8.decode(strBytes, allowMalformed: true));
      } else {
        values.add('');
      }
      curr += len;
    }
  }

  return _NimParsedRecord(rowId, values);
}

List<String> _parseFastestModelsFromSqlite(Uint8List bytes) {
  if (bytes.length < 100) return [];
  final bd = ByteData.sublistView(bytes);
  final int pageSize = bd.getUint16(16);
  if (pageSize == 0) return [];

  final Map<int, String> models = {};
  final List<_NimRunRecord> runs = [];

  final int pageCount = bytes.length ~/ pageSize;
  for (int p = 0; p < pageCount; p++) {
    final int pageStart = p * pageSize;
    final int pageHdr = p > 0 ? pageStart : pageStart + 100;
    if (pageHdr >= bytes.length) break;

    final int pType = bytes[pageHdr];
    if (pType == 13) {
      final int nCells = bd.getUint16(pageHdr + 3);
      final int ptrOffset = pageHdr + 8;

      for (int c = 0; c < nCells; c++) {
        if (ptrOffset + c * 2 + 2 > bytes.length) break;
        final int cellPtr = bd.getUint16(ptrOffset + c * 2);
        final int cellOffset = pageStart + cellPtr;
        if (cellOffset >= bytes.length) continue;

        try {
          final rec = _parseNimRecord(bytes, cellOffset);
          if (rec != null) {
            for (final v in rec.values) {
              if (v is String &&
                  v.contains('/') &&
                  !v.startsWith('SELECT') &&
                  !v.startsWith('CREATE') &&
                  !v.startsWith('HTTP') &&
                  !v.contains(' ')) {
                models[rec.rowId] = v;
              }
            }
            if (rec.values.length >= 5 &&
                rec.values[1] is String &&
                (rec.values[1] as String).contains('T') &&
                rec.values[3] is int &&
                rec.values[4] is int) {
              runs.add(
                _NimRunRecord(
                  runId: rec.rowId,
                  timestamp: rec.values[1] as String,
                  fastestModelId: rec.values[3] as int,
                  fastestTime: rec.values[4] as int,
                ),
              );
            }
          }
        } catch (_) {}
      }
    }
  }

  runs.sort((a, b) => b.runId.compareTo(a.runId));

  final List<String> result = [];
  for (final run in runs) {
    final mName = models[run.fastestModelId];
    if (mName != null &&
        !result.contains(mName) &&
        !AiCopilotService._isReasoningModel(mName)) {
      result.add(mName);
    }
  }
  return result;
}
