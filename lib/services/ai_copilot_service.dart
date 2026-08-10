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
        dotenv.env['NVIDIA_NIM'] ??
        const String.fromEnvironment('NVIDIA_NIM');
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

  static const _defaultModel = 'meta/llama-3.1-8b-instruct';

  static const _systemPrompt =
      'Eres el copiloto de Gasofa, una app española de precios de gasolineras. '
      'Redacta un consejo de 1 o 2 frases, breve y útil, avisando al conductor '
      'sobre si merece la pena desviarse a una gasolinera más barata. '
      'Usa un tono cercano y directo. No inventes datos: usa solo los que se te '
      'proporcionan. Responde siempre en español.';

  static const _detailedSystemPrompt =
      'Eres el copiloto de Gasofa. El conductor quiere saber la mejor estrategia de repostaje para su viaje. '
      'No escribas un informe formal ni largo. Devuelve un análisis MUY VISUAL y SÚPER CONCISO en Markdown. '
      'Usa emojis, frases cortas y viñetas (bullet points). Destaca en negrita los datos clave (paradas sugeridas, litros a llenar, ahorro). '
      'La estructura debe ser: un titular directo, 3 viñetas al grano con la estrategia de paradas y los números, y una conclusión de una sola línea. '
      'Nunca uses palabras como "Asunto", "Objetivo" o "Análisis Detallado".';

  static const _introSystemPrompt =
      'Eres el copiloto de Gasofa, experto en ahorro de combustible. '
      'Ya hemos calculado la estrategia de paradas óptima. '
      'Escribe un mensaje de introducción MUY CORTO (máximo 2 líneas), dinámico y divertido. '
      'Usa algún emoji y menciona de forma natural alguna de las marcas sugeridas si hay paradas, el coste total o el ahorro. '
      'NO hagas viñetas ni listas. Solo anima al conductor comentando el plan de forma conversacional.';

  static const _trendSystemPrompt =
      'Eres el copiloto experto en análisis de datos de Gasofa. '
      'El sistema ya ha calculado matemáticamente la tendencia de precios para esta gasolinera usando los últimos 30 días y generado una predicción a 5 días. '
      'Tu objetivo es redactar un consejo MUY CLARO (máximo 2-3 líneas cortas) para el conductor sobre si le conviene repostar hoy o esperar. '
      'Sé súper directo. Menciona los precios previstos si son relevantes para que quede claro. '
      'Usa un tono cercano y amigable. Usa algún emoji que encaje. '
      'No inventes predicciones, básate ESTRICTAMENTE en los datos. Responde siempre en español.';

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
      maxTokens: 150,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      hasData = true;
      yield chunk;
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
      hasData = true;
      yield chunk;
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
      hasData = true;
      yield chunk;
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
        'Redacta el mensaje introductorio conversacional.';

    final stream = _fetchAiResponseStream(
      systemPrompt: _introSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 100,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      hasData = true;
      yield chunk;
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
        'Basándote solo en esto, dame tu consejo. ¿Debería repostar hoy o esperar? Sé muy claro y justifícalo con la predicción si puedes.';

    final stream = _fetchAiResponseStream(
      systemPrompt: _trendSystemPrompt,
      userPrompt: userPrompt,
      maxTokens: 150,
    );

    bool hasData = false;
    await for (final chunk in stream) {
      hasData = true;
      yield chunk;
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

  static const _speedTxtUrl =
      'https://raw.githubusercontent.com/MauroDruwel/NIMStats/refs/heads/main/top/speed.txt';

  Stream<String> _fetchAiResponseStream({
    required String systemPrompt,
    required String userPrompt,
    required int maxTokens,
  }) async* {
    final apiKey =
        dotenv.env['NVIDIA_NIM'] ??
        const String.fromEnvironment('NVIDIA_NIM');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
    }

    final List<String> models = [];

    if (_isSpeedModelEnabled()) {
      final speedModels = await _fetchSpeedModels();
      for (final m in speedModels) {
        if (!models.contains(m)) {
          models.add(m);
        }
      }
    }

    final modelConfig = _getModel();
    final firebaseModels = modelConfig
        .split(',')
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .toList();
    for (final m in firebaseModels) {
      if (!models.contains(m)) {
        models.add(m);
      }
    }

    if (models.isEmpty) {
      models.add(_defaultModel);
    }

    // Try models sequentially for streaming.
    for (int i = 0; i < models.length; i++) {
      final model = models[i];
      try {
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

        if (kDebugMode) {
          debugPrint('[AiCopilot] Calling $model via endpoint ($_endpoint)...');
        }

        final client = http.Client();
        final response = await client
            .send(request)
            .timeout(const Duration(seconds: 8));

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
                    yield accumulated;
                  }
                }
              } catch (_) {
                // ignore partial json parse errors
              }
            }
          }
          if (receivedData) {
            // Success, don't try next model
            return;
          }
        }

        // Fallback (for Web & Native Android/iOS): if streaming yields no data or times out, execute standard non-streaming POST
        final res = await http.post(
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
        ).timeout(const Duration(seconds: 8));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final choices = data['choices'] as List<dynamic>?;
          if (choices != null && choices.isNotEmpty) {
            final message = choices[0]['message'] as Map<String, dynamic>?;
            final content = message?['content'] as String?;
            if (content != null && content.isNotEmpty) {
              yield content;
              return;
            }
          }
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[AiCopilot] Error for model $model: $e');
        }
      }
    }
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Checks whether fetching the speed model from remote TXT is enabled.
  /// Controlled by Remote Config boolean key: `copilot_use_speed_model`.
  /// Defaults to `true` in Firebase Remote Config.
  bool _isSpeedModelEnabled() {
    try {
      final config = FirebaseRemoteConfig.instance;
      final val = config.getValue('copilot_use_speed_model');
      if (val.source != ValueSource.valueStatic) {
        return val.asBool();
      }
      return config.getBool('copilot_use_speed_model');
    } catch (_) {
      return true;
    }
  }

  /// Fetches model names from the speed TXT endpoint.
  Future<List<String>> _fetchSpeedModels() async {
    try {
      final response = await http
          .get(Uri.parse(_speedTxtUrl))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final content = response.body.trim();
        if (content.isNotEmpty) {
          final lines = content
              .split(RegExp(r'[\r\n]+'))
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty && !line.startsWith('#'))
              .toList();
          if (lines.isNotEmpty) {
            if (kDebugMode) {
              debugPrint('[AiCopilot] Speed TXT model(s): $lines');
            }
            return lines;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AiCopilot] Failed to fetch speed TXT model: $e');
      }
    }
    return [];
  }

  /// Reads the AI model name from Firebase Remote Config.
  String _getModel() {
    try {
      final model = FirebaseRemoteConfig.instance.getString('copilot_ai_model');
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
