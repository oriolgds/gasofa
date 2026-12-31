/// State management for the Route Mode feature.
///
/// Orchestrates:
/// - User input (origin / destination)
/// - OSRM route fetching via [RouteService]
/// - Filtering stations along the route
/// - Triggering the AI copilot analysis
library;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../services/place_suggestions_service.dart';
import '../services/route_service.dart';
import '../services/ai_copilot_service.dart';
import '../models/refuel_strategy.dart';
import '../models/user_discount.dart';
import '../models/discount_applier.dart';

// ─── Route mode state ─────────────────────────────────────────────────────────

enum RouteMode { none, inputting, loading, active }

// ─── Provider ────────────────────────────────────────────────────────────────

class RouteProvider extends ChangeNotifier {
  final RouteService _routeService = RouteService();
  final AiCopilotService _copilot = AiCopilotService();

  // ── State ──────────────────────────────────────────────────────────────────

  RouteMode _routeMode = RouteMode.none;
  PlaceSuggestion? _origin;
  PlaceSuggestion? _destination;
  RouteResult? _routeResult;
  List<StationOnRoute> _stationsOnRoute = [];
  StationOnRoute? _bestDetour;
  StationOnRoute? _routeStation;
  String? _copilotMessage;
  String? _copilotDetailedMessage;
  bool _isCopilotGenerating = false;
  bool _isCopilotDetailedGenerating = false;
  DetourAnalysis? _copilotAnalysis;
  RefuelStrategy? _refuelStrategy;
  String? _errorMessage;
  double _radiusKm = 5.0;

  List<UserDiscount> _userDiscounts = [];
  FuelType _lastFuelType = FuelType.gasolina95;
  double? _lastTankCapacityLiters;
  double? _lastConsumptionPer100km;
  double? _lastCurrentFuelFraction;
  bool _lastIsRoundTrip = false;

  // ── Getters ────────────────────────────────────────────────────────────────

  RouteMode get routeMode => _routeMode;
  PlaceSuggestion? get origin => _origin;
  PlaceSuggestion? get destination => _destination;
  RouteResult? get routeResult => _routeResult;
  List<StationOnRoute> get stationsOnRoute => _stationsOnRoute;
  StationOnRoute? get bestDetour => _bestDetour;
  StationOnRoute? get routeStation => _routeStation;
  String? get copilotMessage => _copilotMessage;
  String? get copilotDetailedMessage => _copilotDetailedMessage;
  bool get isCopilotGenerating => _isCopilotGenerating;
  bool get isCopilotDetailedGenerating => _isCopilotDetailedGenerating;
  DetourAnalysis? get copilotAnalysis => _copilotAnalysis;
  RefuelStrategy? get refuelStrategy => _refuelStrategy;
  String? get errorMessage => _errorMessage;
  double get radiusKm => _radiusKm;
  bool get isActive => _routeMode == RouteMode.active;
  bool get isLoading => _routeMode == RouteMode.loading;
  bool get isInputting => _routeMode == RouteMode.inputting;
  bool get hasCopilot => _copilotAnalysis != null;

  void updateUserDiscounts(List<UserDiscount> discounts) {
    _userDiscounts = discounts;
    if (_routeResult != null) {
      _recalculateCurrentStrategy();
    }
  }

  void _recalculateCurrentStrategy() {
    if (_routeResult == null) return;

    // Re-sort existing stations along route using new user discounts
    _stationsOnRoute.sort((a, b) {
      final pa =
          DiscountApplier.applyDiscounts(
            a.station,
            a.station.getPrice(_lastFuelType),
            _userDiscounts,
          ) ??
          a.station.getPrice(_lastFuelType) ??
          0.0;
      final pb =
          DiscountApplier.applyDiscounts(
            b.station,
            b.station.getPrice(_lastFuelType),
            _userDiscounts,
          ) ??
          b.station.getPrice(_lastFuelType) ??
          0.0;
      return pa.compareTo(pb);
    });

    final pair = _routeService.getBestDetourPair(_stationsOnRoute);
    _bestDetour = pair?.detour;
    _routeStation = pair?.onRoute;

    if (pair != null) {
      _runCopilotAnalysis(_lastFuelType);
    }

    if (_refuelStrategy != null &&
        _lastTankCapacityLiters != null &&
        _lastConsumptionPer100km != null &&
        _lastCurrentFuelFraction != null) {
      generateMultiStopStrategy(
        tankCapacityLiters: _lastTankCapacityLiters!,
        consumptionPer100km: _lastConsumptionPer100km!,
        currentFuelFraction: _lastCurrentFuelFraction!,
        fuelType: _lastFuelType,
        isRoundTrip: _lastIsRoundTrip,
      );
    } else {
      notifyListeners();
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  void startInputting() {
    _routeMode = RouteMode.inputting;
    notifyListeners();
  }

  void cancelInput() {
    _routeMode = RouteMode.none;
    notifyListeners();
  }

  void setOrigin(PlaceSuggestion suggestion) {
    _origin = suggestion;
    notifyListeners();
  }

  /// Set origin from GPS position using a synthetic PlaceSuggestion.
  void setOriginFromPosition(Position position) {
    _origin = PlaceSuggestion(
      displayName: 'Mi ubicación',
      fullName: 'Mi ubicación actual',
      lat: position.latitude,
      lng: position.longitude,
    );
    notifyListeners();
  }

  void setDestination(PlaceSuggestion suggestion) {
    _destination = suggestion;
    notifyListeners();
  }

  /// Invalidates the selected origin when the user edits or clears the field.
  void clearOrigin() {
    if (_origin == null) return;
    _origin = null;
    notifyListeners();
  }

  /// Invalidates the selected destination when the user edits or clears the field.
  void clearDestination() {
    if (_destination == null) return;
    _destination = null;
    notifyListeners();
  }

  void swapOriginDestination() {
    final tmp = _origin;
    _origin = _destination;
    _destination = tmp;
    notifyListeners();
  }

  /// Sets the search radius (km) around the route for station filtering.
  void setRadiusKm(double km) {
    final clamped = km.clamp(1.0, 20.0);
    if (_radiusKm == clamped) return;
    _radiusKm = clamped;
    notifyListeners();
  }

  /// Main entry: fetch route, filter stations, run copilot.
  Future<void> calculateRoute({
    required List<GasStation> allStations,
    required FuelType fuelType,
  }) async {
    if (_origin == null || _destination == null) return;

    _lastFuelType = fuelType;

    _routeMode = RouteMode.loading;
    _errorMessage = null;
    _routeResult = null;
    _stationsOnRoute = [];
    _bestDetour = null;
    _routeStation = null;
    _copilotMessage = null;
    _copilotDetailedMessage = null;
    _isCopilotGenerating = false;
    _isCopilotDetailedGenerating = false;
    _copilotAnalysis = null;
    _refuelStrategy = null;
    notifyListeners();

    // 1. Fetch route from OSRM
    final result = await _routeService.getRoute(
      LatLng(_origin!.lat, _origin!.lng),
      LatLng(_destination!.lat, _destination!.lng),
    );

    if (result == null) {
      _errorMessage =
          'No se pudo calcular la ruta. Comprueba tu conexión e inténtalo de nuevo.';
      _routeMode = RouteMode.inputting;
      notifyListeners();
      return;
    }

    _routeResult = result;

    // 2. Filter stations along the route
    _stationsOnRoute = _routeService.getStationsAlongRoute(
      stations: allStations,
      routePoints: result.points,
      radiusKm: _radiusKm,
      fuelType: fuelType,
      userDiscounts: _userDiscounts,
    );

    // 3. Pick best pair for copilot
    final pair = _routeService.getBestDetourPair(_stationsOnRoute);
    if (pair != null) {
      _bestDetour = pair.detour;
      _routeStation = pair.onRoute;

      // 4. Run copilot analysis in background (non-blocking for UI)
      _runCopilotAnalysis(fuelType);
    }

    _routeMode = RouteMode.active;
    notifyListeners();
  }

  /// Re-applies station filtering with the current radius, keeping the route.
  Future<void> refreshStations({
    required List<GasStation> allStations,
    required FuelType fuelType,
  }) async {
    if (_routeResult == null) return;
    _lastFuelType = fuelType;

    _stationsOnRoute = _routeService.getStationsAlongRoute(
      stations: allStations,
      routePoints: _routeResult!.points,
      radiusKm: _radiusKm,
      fuelType: fuelType,
      userDiscounts: _userDiscounts,
    );

    final pair = _routeService.getBestDetourPair(_stationsOnRoute);
    _bestDetour = pair?.detour;
    _routeStation = pair?.onRoute;
    _copilotMessage = null;
    _copilotDetailedMessage = null;
    _isCopilotGenerating = false;
    _isCopilotDetailedGenerating = false;
    _copilotAnalysis = null;

    if (pair != null) _runCopilotAnalysis(fuelType);
    notifyListeners();
  }

  void cancelActiveRoute() {
    _routeMode = RouteMode.inputting;
    _routeResult = null;
    _stationsOnRoute = [];
    _bestDetour = null;
    _routeStation = null;
    _copilotMessage = null;
    _copilotDetailedMessage = null;
    _isCopilotGenerating = false;
    _isCopilotDetailedGenerating = false;
    _copilotAnalysis = null;
    _refuelStrategy = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearRoute() {
    _routeMode = RouteMode.none;
    // Keep _origin/_destination so the previous route can be recalculated
    // when the input panel is reopened.
    _routeResult = null;
    _stationsOnRoute = [];
    _bestDetour = null;
    _routeStation = null;
    _copilotMessage = null;
    _copilotDetailedMessage = null;
    _isCopilotGenerating = false;
    _isCopilotDetailedGenerating = false;
    _copilotAnalysis = null;
    _refuelStrategy = null;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Public Multi-Stop Generation ───────────────────────────────────────────

  Future<void> generateMultiStopStrategy({
    required double tankCapacityLiters,
    required double consumptionPer100km,
    required double currentFuelFraction,
    required FuelType fuelType,
    bool isRoundTrip = false,
  }) async {
    if (_routeResult == null || _origin == null) return;

    _lastTankCapacityLiters = tankCapacityLiters;
    _lastConsumptionPer100km = consumptionPer100km;
    _lastCurrentFuelFraction = currentFuelFraction;
    _lastFuelType = fuelType;
    _lastIsRoundTrip = isRoundTrip;

    _copilotDetailedMessage = null;
    _isCopilotDetailedGenerating = false;
    _refuelStrategy = null;
    notifyListeners();

    // Enrich top candidate stations with OSRM precise distance
    final originLatLng = LatLng(_origin!.lat, _origin!.lng);
    final enrichedStations = await _routeService.enrichWithAccurateDistances(
      originLatLng,
      _stationsOnRoute,
    );

    _refuelStrategy = _copilot.calculateMultiStopStrategy(
      routeDistanceKm: _routeResult!.distanceKm,
      tankCapacityLiters: tankCapacityLiters,
      consumptionPer100km: consumptionPer100km,
      currentFuelFraction: currentFuelFraction,
      candidateStations: enrichedStations,
      fuelType: fuelType,
      userDiscounts: _userDiscounts,
      isRoundTrip: isRoundTrip,
    );
    notifyListeners(); // Show cards immediately

    if (!await _copilot.isCopilotEnabled()) {
      // Copilot disabled in remote config: the stops are still shown, just
      // without the AI intro message.
      _copilotDetailedMessage = null;
      _isCopilotDetailedGenerating = false;
      notifyListeners();
      return;
    }

    final stream = _copilot.getMultiStopIntroMessageStream(
      strategy: _refuelStrategy!,
      isRoundTrip: isRoundTrip,
    );

    _copilotDetailedMessage = '';
    _isCopilotDetailedGenerating = true;
    stream.listen(
      (chunk) {
        _copilotDetailedMessage = chunk;
        notifyListeners();
      },
      onDone: () {
        _isCopilotDetailedGenerating = false;
        notifyListeners();
      },
      onError: (e) {
        _isCopilotDetailedGenerating = false;
        if (kDebugMode) {
          debugPrint('[RouteProvider] Error in multi-stop stream: $e');
        }
      },
    );
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  Future<void> _runCopilotAnalysis(FuelType fuelType) async {
    if (_bestDetour == null || _routeStation == null) return;

    if (!await _copilot.isCopilotEnabled()) {
      _copilotAnalysis = null;
      _copilotMessage = null;
      _copilotDetailedMessage = null;
      _isCopilotGenerating = false;
      _isCopilotDetailedGenerating = false;
      notifyListeners();
      return;
    }

    final detourPrice =
        DiscountApplier.applyDiscounts(
          _bestDetour!.station,
          _bestDetour!.station.getPrice(fuelType),
          _userDiscounts,
        ) ??
        0.0;
    final routePrice =
        DiscountApplier.applyDiscounts(
          _routeStation!.station,
          _routeStation!.station.getPrice(fuelType),
          _userDiscounts,
        ) ??
        0.0;

    final analysis = _copilot.calculateDetour(
      routePrice: routePrice,
      detourPrice: detourPrice,
      extraDistanceKm: _bestDetour!.extraDistanceKm,
    );

    // Assign analysis synchronously so the banner can render instantly
    _copilotAnalysis = analysis;
    notifyListeners();

    // 1. Fetch short message first to show in the banner immediately
    final messageStream = _copilot.getCopilotMessageStream(
      analysis: analysis,
      detourStationName: _bestDetour!.station.name,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: _bestDetour!.extraDistanceKm,
    );

    _copilotMessage = '';
    _isCopilotGenerating = true;
    messageStream.listen(
      (chunk) {
        _copilotMessage = chunk;
        notifyListeners();
      },
      onDone: () {
        _isCopilotGenerating = false;
        notifyListeners();
      },
      onError: (e) {
        _isCopilotGenerating = false;
        if (kDebugMode) {
          debugPrint('[RouteProvider] Error in copilot stream: $e');
        }
      },
    );

    // We only compute the basic detailed message here for backward compatibility.
    // The full multi-stop message is computed on-demand via generateMultiStopStrategy.
    final detailedStream = _copilot.getCopilotDetailedMessageStream(
      analysis: analysis,
      detourStationName: _bestDetour!.station.name,
      detourPrice: detourPrice,
      routePrice: routePrice,
      extraDistanceKm: _bestDetour!.extraDistanceKm,
    );

    _isCopilotDetailedGenerating = true;
    detailedStream.listen(
      (chunk) {
        if (_refuelStrategy == null) {
          _copilotDetailedMessage = chunk;
          notifyListeners();
        }
      },
      onDone: () {
        _isCopilotDetailedGenerating = false;
        notifyListeners();
      },
      onError: (e) {
        _isCopilotDetailedGenerating = false;
        if (kDebugMode) {
          debugPrint('[RouteProvider] Error fetching detailed AI message: $e');
        }
      },
    );
  }
}
