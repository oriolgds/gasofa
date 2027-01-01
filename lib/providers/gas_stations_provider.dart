/// Main state management provider for gas stations
/// Now uses Isar database for caching and incremental updates
/// Optimized with Isolate-based sorting and pre-calculated price thresholds
library;

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart'
    hide LocationServiceDisabledException;
import '../models/fuel_type.dart';
import '../models/gas_station.dart';
import '../models/country.dart';
import '../models/station_entity.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/distance_service.dart';
import '../services/brand_service.dart';
import '../services/database_service.dart';
import '../services/province_lookup_service.dart';
import '../services/geocoding_service.dart';
import '../services/adapters/fuel_api_adapter.dart';
import '../services/adapters/france_adapter.dart';
import '../services/adapters/portugal_adapter.dart';
import '../services/adapters/uk_adapter.dart';
import '../services/adapters/andorra_adapter.dart';
import '../models/discount_applier.dart';
import '../models/user_discount.dart';
import '../services/analytics_service.dart';
import '../services/widget_sync_service.dart';
import '../services/preferences_service.dart';
import '../services/community_price_service.dart';
import '../config/constants.dart';

enum SortMode { price, distance, combined }

/// Converts a network/IO exception into a short, user-friendly Spanish message.
String _friendlyError(Object e) {
  final msg = e.toString().toLowerCase();
  if (msg.contains('socketexception') ||
      msg.contains('failed host lookup') ||
      msg.contains('no address associated') ||
      msg.contains('network is unreachable') ||
      msg.contains('connection refused') ||
      msg.contains('software caused connection abort') ||
      msg.contains('clientexception')) {
    return 'Sin conexión a internet. Comprueba tu red e inténtalo de nuevo.';
  }
  if (msg.contains('timeoutexception') ||
      msg.contains('connection timed out') ||
      msg.contains('timed out')) {
    return 'La conexión tardó demasiado. Inténtalo de nuevo.';
  }
  if (msg.contains('handshakeexception') ||
      msg.contains('certificate') ||
      msg.contains('tlsexception')) {
    return 'Error de seguridad en la conexión. Inténtalo más tarde.';
  }
  if (msg.contains('location service') && msg.contains('disabled')) {
    return 'Los servicios de ubicación están desactivados. Por favor, actívalos en los ajustes de tu dispositivo.';
  }
  // Generic fallback — no raw URL or stack trace
  return 'No se han podido cargar los datos. Inténtalo de nuevo.';
}

enum LoadingState { idle, loading, syncing, loaded, error }

class GasStationsProvider extends ChangeNotifier {
  /// Centralized logging/error reporting following project conventions:
  /// - Wrap console logs in [kDebugMode] to prevent leaking internal details in release.
  /// - Report non-network errors to Firebase Crashlytics for production tracking.
  void _logError(String message, Object error, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('$message: $error');
    }

    // Only report significant/unexpected errors to Crashlytics in production.
    // Avoid reporting common network connectivity issues.
    final errorStr = error.toString().toLowerCase();
    final isNetworkError =
        errorStr.contains('socketexception') ||
        errorStr.contains('failed host lookup') ||
        errorStr.contains('no address associated') ||
        errorStr.contains('network is unreachable') ||
        errorStr.contains('connection refused') ||
        errorStr.contains('software caused connection abort') ||
        errorStr.contains('clientexception') ||
        errorStr.contains('timeoutexception') ||
        errorStr.contains('connection timed out') ||
        errorStr.contains('timed out') ||
        errorStr.contains('handshakeexception') ||
        errorStr.contains('certificate') ||
        errorStr.contains('tlsexception');

    if (!isNetworkError && !kDebugMode && !kIsWeb) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: message,
      );
    }
  }

  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();
  final DistanceService _distanceService = DistanceService();
  final DatabaseService _databaseService = DatabaseService();
  final GeocodingService _geocodingService = GeocodingService();

  final ProvinceLookupService _provinceLookupService = ProvinceLookupService();

  static const String _prefsKeyFuelType = 'selected_fuel_type';
  static const String _prefsKeyVisibleProvinces = 'visible_provinces';
  static const String _prefsKeyListStationIds = 'list_station_ids';
  static const String _prefsKeyLastLat = 'last_latitude';
  static const String _prefsKeyLastLng = 'last_longitude';
  static const String _prefsKeyFavorites = 'favorite_station_ids';
  static const String _prefsKeyHideCooperatives = 'hide_cooperatives';
  static const String _prefsKeyIsOpen24h = 'is_open_24h';
  static const String _prefsKeyMinPriceFilter = 'min_price_filter';
  static const String _prefsKeyMaxPriceFilter = 'max_price_filter';
  static const String _prefsKeySearchRadiusKm = 'search_radius_km';
  static const String _prefsKeySelectedBrands = 'selected_brands';
  static const String _prefsKeySortMode = 'sort_mode';
  static const String _prefsKeyCountry = 'selected_country';

  // Country-specific adapters (lazy-initialized)
  static final Map<Country, FuelApiAdapter> _adapters = {
    Country.france: FranceAdapter(),
    Country.portugal: PortugalAdapter(),
    // Country.italy: ItalyAdapter(), // Temporarily disabled
    Country.uk: UkAdapter(),
    Country.andorra: AndorraAdapter(),
  };

  // State
  List<GasStation> _stations = [];
  LoadingState _loadingState = LoadingState.idle;
  String? _errorMessage;
  String? _locationError;
  String? get locationError => _locationError;

  Future<void>? _dbLoadFuture;
  int _retryCount = 0;
  int _retryCountdown = 0;
  Timer? _retryTimer;
  Timer? _countdownTimer;

  int get retryCountdown => _retryCountdown;
  int get retryCount => _retryCount;

  void clearLocationError() {
    _locationError = null;
    notifyListeners();
  }

  FuelType _selectedFuelType = FuelType.gasolina95;
  bool _isFuelTypeLoaded = false;
  Country _selectedCountry = Country.spain;
  String? _selectedProvinceCode;
  SortMode _sortMode = SortMode.combined;
  Position? _userPosition;
  bool _useLocation = false;
  String _searchQuery = '';
  final Set<String> _loadedProvinceCodes =
      {}; // Track which provinces we've loaded
  final Set<String> _sessionNetworkFetchedProvinces =
      {}; // Track provinces network-fetched in current session
  Set<String> _visibleProvinceCodes =
      {}; // Track current + nearby provinces (Live/Temp)
  final Set<Country> _sessionFetchedCountries = {};

  // City geocoding filter state
  double? _cityFilterLat;
  double? _cityFilterLng;
  String? _cityFilterName;
  bool _isGeocodingLoading = false;
  String? _geocodingError;
  double _searchRadiusKm = 30.0;
  Set<String> _favoriteStationIds = {}; // Track favorite stations

  // Additional filters state
  bool _hideCooperatives = false;
  bool _isOpen24h = false;
  double? _minPriceFilter;
  double? _maxPriceFilter;

  // Brand filter state
  final Set<String> _selectedBrands = {};
  List<UserDiscount> _userDiscounts = [];

  void updateUserDiscounts(List<UserDiscount> discounts) {
    _userDiscounts = discounts;
    _updateCachedPrices().then((_) {
      _sortListStationsAsync();
    });
  }

  List<Map<String, dynamic>> get _serializedDiscounts {
    return _userDiscounts.map((d) {
      double extraPercent = 0.0;
      double extraCents = 0.0;
      final visibleRules = <Map<String, dynamic>>[];

      for (var r in d.rules) {
        if (r.target == '_percent') {
          extraPercent += double.tryParse(r.value ?? '') ?? 0.0;
        } else if (r.target == '_cents') {
          extraCents += double.tryParse(r.value ?? '') ?? 0.0;
        } else {
          visibleRules.add({
            'target': r.target?.toLowerCase(),
            'value': r.value?.toLowerCase(),
            'logicalOperator': r.logicalOperator,
          });
        }
      }

      return {
        'isEnabled': d.isEnabled,
        'isPercentage': d.isPercentage,
        'amount': d.amount,
        'stationIds': d.stationIds,
        'extraPercent': extraPercent,
        'extraCents': extraCents,
        'rules': visibleRules,
      };
    }).toList();
  }

  Map<String, double> _cachedDiscountedPrices = {};
  bool _isUpdatingPrices = false;
  bool _needsPriceUpdate = false;

  Future<void> _updateCachedPrices() async {
    if (_stations.isEmpty) return;
    if (_isUpdatingPrices) {
      _needsPriceUpdate = true;
      return;
    }
    _isUpdatingPrices = true;
    _needsPriceUpdate = false;

    try {
      final result = await compute(_calculatePricesWorker, {
        'stations': _stations,
        'fuelType': _selectedFuelType,
        'discounts': _serializedDiscounts,
      });
      _cachedDiscountedPrices = result['prices'] as Map<String, double>;
      _excellentStationIds.clear();
      _excellentStationIds.addAll(result['excellentIds'] as Set<String>);
      updateLowHighThresholds();
    } catch (e, stack) {
      _logError('Error calculating prices', e, stack);
    } finally {
      _isUpdatingPrices = false;
      if (_needsPriceUpdate) {
        _updateCachedPrices().then((_) => notifyListeners());
      }
    }
  }

  /// Syncs verified community prices once from backend and applies them to all station models.
  Future<void> _syncAndApplyCommunityPrices() async {
    try {
      await CommunityPriceService().syncVerifiedPrices(
        country: _selectedCountry.code,
      );
      await _applyVerifiedCommunityPrices();
    } catch (e, stack) {
      _logError('Error syncing community prices', e, stack);
    }
  }

  /// Applies active verified community prices stored in Isar to in-memory station models.
  Future<void> _applyVerifiedCommunityPrices() async {
    try {
      final verifiedMap = await _databaseService
          .getVerifiedCommunityPricesMap();
      if (verifiedMap.isEmpty) return;

      bool updatedAny = false;
      for (final station in _stations) {
        final overrides = verifiedMap[station.id];
        if (overrides != null && overrides.isNotEmpty) {
          for (final entry in overrides.entries) {
            final fuelType = FuelType.values.firstWhere(
              (f) => f.name == entry.key,
              orElse: () => FuelType.gasolina95,
            );
            if (entry.value > 0 && station.prices[fuelType] != entry.value) {
              station.prices[fuelType] = entry.value;
              updatedAny = true;
            }
          }
        }
      }

      if (updatedAny) {
        await _updateCachedPrices();
        if (_selectedCountry.usesRegionalLoading) {
          await _updateListStationsAndSort();
        } else {
          _listStations = _stations
              .where((s) => s.country == _selectedCountry)
              .toList();
          await _sortListStationsAsync();
        }
        notifyListeners();
      }
    } catch (e, stack) {
      _logError('Error applying verified community prices', e, stack);
    }
  }

  static Map<String, dynamic> _calculatePricesWorker(
    Map<String, dynamic> args,
  ) {
    final List<GasStation> stations = args['stations'];
    final FuelType fuelType = args['fuelType'];
    final List<Map<String, dynamic>> discountsData = args['discounts'] ?? [];

    for (var discount in discountsData) {
      final stationIds = discount['stationIds'];
      if (stationIds != null && stationIds is List) {
        discount['stationIdsSet'] = Set<String>.from(stationIds);
      }
    }

    final Map<String, double> prices = {};
    for (int i = 0; i < stations.length; i++) {
      final s = stations[i];
      if (s.hasPrice(fuelType)) {
        final price = DiscountApplier.applyDiscountsRaw(
          s,
          s.getPrice(fuelType),
          discountsData,
        );
        if (price != null) {
          prices[s.id] = price;
        }
      }
    }
    final Map<String, List<GasStation>> provinceGroups = {};
    for (final s in stations) {
      if (s.hasPrice(fuelType)) {
        final key = '${s.country.code}_${s.province}';
        provinceGroups.putIfAbsent(key, () => []).add(s);
      }
    }

    final Set<String> excellentIds = {};
    for (final list in provinceGroups.values) {
      if (list.isEmpty) continue;

      final List<double> lowestPrices = [];
      for (final s in list) {
        final price = prices[s.id] ?? s.getPrice(fuelType)!;
        if (lowestPrices.length < 5) {
          lowestPrices.add(price);
          lowestPrices.sort();
        } else if (price < lowestPrices.last) {
          lowestPrices[4] = price;
          lowestPrices.sort();
        }
      }

      double thresholdPrice = lowestPrices.last;

      for (final s in list) {
        final price = prices[s.id] ?? s.getPrice(fuelType)!;
        if (price <= thresholdPrice) {
          excellentIds.add(s.id);
        }
      }
    }

    return {'prices': prices, 'excellentIds': excellentIds};
  }

  // Stable List Data (Buffered) - Used by List View
  List<GasStation> _listStations = [];
  Set<String> _listVisibleProvinceNames = {};

  // Instant Context Switching Cache
  List<GasStation>? _gpsCachedListStations;

  // Caching and Optimization
  String? _processingStatus;
  Timer? _searchDebounce;
  StreamSubscription<Position>? _locationSubscription;

  // Map Center tracking for dynamic regional loading
  double? _mapCenterLat;
  double? _mapCenterLng;

  // Pre-calculated thresholds for the current LIST list (not global)
  // ensuring O(1) checks in list rendering instead of O(N)
  final Set<String> _excellentStationIds = {};
  final Map<Country, double> _lowPriceThresholdsByCountry = {};
  final Map<Country, double> _highPriceThresholdsByCountry = {};
  final Map<Country, double> _minPriceByCountry = {};
  final Map<Country, double> _maxPriceByCountry = {};

  // Getters
  List<GasStation> get stations => _stations;
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;
  FuelType get selectedFuelType => _selectedFuelType;
  bool get isFuelTypeLoaded => _isFuelTypeLoaded;
  Country get selectedCountry => _selectedCountry;
  String? get selectedProvinceCode => _selectedProvinceCode;
  SortMode get sortMode => _sortMode;
  Position? get userPosition => _userPosition;
  bool get useLocation => _useLocation;
  bool get hasLocation => _userPosition != null;
  String get searchQuery => _searchQuery;
  String? get processingStatus => _processingStatus;

  // City filter getters
  bool get hasCityFilter => _cityFilterLat != null && _cityFilterLng != null;
  String? get cityFilterName => _cityFilterName;
  bool get isGeocodingLoading => _isGeocodingLoading;
  String? get geocodingError => _geocodingError;
  double get searchRadiusKm => _searchRadiusKm;

  void setSearchRadius(double km) {
    final clamped = km.clamp(5.0, 100.0);
    if (_searchRadiusKm == clamped) return;
    AnalyticsService.logFilterChanged('search_radius', clamped);
    final oldRadius = _searchRadiusKm;
    _searchRadiusKm = clamped;
    _saveFiltersState();
    _updateFilteredStationsAsync();

    // If radius expanded, check if we reached an unfetched border country/province
    if (clamped > oldRadius) {
      final double? targetLat =
          _cityFilterLat ?? _userPosition?.latitude ?? _mapCenterLat;
      final double? targetLng =
          _cityFilterLng ?? _userPosition?.longitude ?? _mapCenterLng;
      if (targetLat != null && targetLng != null) {
        _loadBorderStationsIfNeeded(targetLat, targetLng, _selectedCountry);
      }
    }
  }

  // Favorites
  Set<String> get favoriteStationIds => _favoriteStationIds;

  // Additional filters
  bool get hideCooperatives => _hideCooperatives;
  bool get isOpen24h => _isOpen24h;
  double? get minPriceFilter => _minPriceFilter;
  double? get maxPriceFilter => _maxPriceFilter;

  void setHideCooperatives(bool hide) {
    if (_hideCooperatives == hide) return;
    AnalyticsService.logFilterChanged('hide_cooperatives', hide);
    _hideCooperatives = hide;
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  void setIsOpen24h(bool isOpen) {
    if (_isOpen24h == isOpen) return;
    AnalyticsService.logFilterChanged('is_open_24h', isOpen);
    _isOpen24h = isOpen;
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  void setPriceRange(double? min, double? max) {
    if (_minPriceFilter == min && _maxPriceFilter == max) return;
    AnalyticsService.logFilterChanged('price_range_min', min);
    AnalyticsService.logFilterChanged('price_range_max', max);
    _minPriceFilter = min;
    _maxPriceFilter = max;
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  // Helper to get available min/max prices from loaded stations
  // This calculates bounds based on loaded data for sliders.
  double get globalMinPriceAvailable {
    if (_stations.isEmpty) return 0.5;
    double minPrice = double.infinity;
    for (final s in _stations) {
      final price = s.getPrice(_selectedFuelType);
      if (price != null && price < minPrice) {
        minPrice = price;
      }
    }
    return minPrice == double.infinity ? 0.5 : minPrice;
  }

  double get globalMaxPriceAvailable {
    if (_stations.isEmpty) return 3.0;
    double maxPrice = -double.infinity;
    for (final s in _stations) {
      final price = s.getPrice(_selectedFuelType);
      if (price != null && price > maxPrice) {
        maxPrice = price;
      }
    }
    return maxPrice == -double.infinity ? 3.0 : maxPrice;
  }

  int get activeAdditionalFiltersCount {
    int count = 0;
    if (_selectedBrands.isNotEmpty) count++;
    if (_hideCooperatives) count++;
    if (_isOpen24h) count++;
    if (_minPriceFilter != null || _maxPriceFilter != null) count++;
    return count;
  }

  void clearAllFilters() {
    _selectedBrands.clear();
    _hideCooperatives = false;
    _isOpen24h = false;
    _minPriceFilter = null;
    _maxPriceFilter = null;
    _searchRadiusKm = 30.0;
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  // Brands
  Set<String> get selectedBrands => _selectedBrands;

  List<String> get availableBrands {
    final brandIds = BrandService().getBrandsForCountry(_selectedCountry.code);
    final brands = brandIds
        .map((id) => BrandService.formatBrandName(id))
        .toList();
    brands.sort();
    brands.add('Otros');
    return brands;
  }

  void toggleBrandFilter(String brand) {
    if (_selectedBrands.contains(brand)) {
      _selectedBrands.remove(brand);
    } else {
      _selectedBrands.add(brand);
    }
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  void clearBrandFilters() {
    if (_selectedBrands.isEmpty) return;
    _selectedBrands.clear();
    _saveFiltersState();
    _updateFilteredStationsAsync();
  }

  List<GasStation> get favoriteStations {
    final favList = _stations
        .where((s) => _favoriteStationIds.contains(s.id))
        .toList();
    if (favList.isEmpty) return favList;

    return _sortStationsWorker({
      'stations': favList,
      'mode': _sortMode,
      'fuelType': _selectedFuelType,
      'cachedPrices': _cachedDiscountedPrices,
    });
  }

  bool isFavorite(String stationId) => _favoriteStationIds.contains(stationId);

  Future<void> _syncWidget() async {
    try {
      final localizedFuelName = _selectedFuelType.getLocalizedName(
        _selectedCountry,
      );
      await WidgetSyncService.syncFavorites(
        favoriteStations: favoriteStations,
        selectedFuelType: _selectedFuelType,
        userDiscounts: _userDiscounts,
        localizedFuelName: localizedFuelName,
        getCategoryForStation: getCategoryForStation,
      );
    } catch (e, stack) {
      _logError('Error syncing widget', e, stack);
    }
  }

  Future<void> toggleFavorite(String stationId) async {
    if (_favoriteStationIds.contains(stationId)) {
      _favoriteStationIds.remove(stationId);
    } else {
      _favoriteStationIds.add(stationId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKeyFavorites, _favoriteStationIds.toList());
    _syncWidget();
  }

  // Public thresholds per country
  double? getLowPriceThreshold([Country? country]) {
    final targetCountry = country ?? _selectedCountry;
    return _lowPriceThresholdsByCountry[targetCountry];
  }

  double? getHighPriceThreshold([Country? country]) {
    final targetCountry = country ?? _selectedCountry;
    return _highPriceThresholdsByCountry[targetCountry];
  }

  double? get lowPriceThreshold => getLowPriceThreshold();
  double? get highPriceThreshold => getHighPriceThreshold();

  GasStationsProvider() {
    // Load brand logos in background (non-blocking)
    BrandService().loadBrands();
    // Initial fetch from DB
    _dbLoadFuture = _loadFromDatabase();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _bgLoadTimer?.cancel();
    _locationSubscription?.cancel();
    _cancelRetryTimers();
    super.dispose();
  }

  void _cancelRetryTimers() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _retryCountdown = 0;
  }

  void _scheduleRetry() {
    _cancelRetryTimers();

    _retryCount++;

    // Exponential backoff capped at 60 seconds (5s, 10s, 20s, 40s, 60s...)
    int delaySeconds = 5;
    if (_retryCount == 2) {
      delaySeconds = 10;
    } else if (_retryCount == 3) {
      delaySeconds = 20;
    } else if (_retryCount == 4) {
      delaySeconds = 40;
    } else if (_retryCount >= 5) {
      delaySeconds = 60;
    }

    _retryCountdown = delaySeconds;
    notifyListeners();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_retryCountdown > 1) {
        _retryCountdown--;
        notifyListeners();
      } else {
        _countdownTimer?.cancel();
        _countdownTimer = null;
        _retryCountdown = 0;
        notifyListeners();
      }
    });

    _retryTimer = Timer(Duration(seconds: delaySeconds), () {
      if (kDebugMode) {
        debugPrint('Auto-retrying fetchStations (attempt #$_retryCount)...');
      }
      fetchStations();
    });
  }

  /// Cached list of stations filtered for the map to prevent recalculating on every frame
  List<GasStation>? _allFilteredStationsCache;

  void _invalidateAllFilteredStationsCache() {
    _allFilteredStationsCache = null;
  }

  /// Get all stations filtered by search and fuel, but NOT by province (for Map)
  List<GasStation> get allFilteredStations {
    if (_allFilteredStationsCache != null) {
      return _allFilteredStationsCache!;
    }

    // 1. Select source list
    final List<GasStation> sourceList = _stations;

    // 2. Filter by search query and price availability
    final bool hasSearchQuery = _searchQuery.isNotEmpty;
    final String lowerSearchQuery = hasSearchQuery
        ? _searchQuery.toLowerCase()
        : '';

    _allFilteredStationsCache = sourceList
        .where((s) {
          if (!s.hasPrice(_selectedFuelType)) return false;

          final price = s.getPrice(_selectedFuelType);
          if (_minPriceFilter != null &&
              price != null &&
              price < _minPriceFilter!) {
            return false;
          }
          if (_maxPriceFilter != null &&
              price != null &&
              price > _maxPriceFilter!) {
            return false;
          }

          if (_selectedBrands.isNotEmpty &&
              !_selectedBrands.contains(s.brand)) {
            return false;
          }

          if (_hideCooperatives && s.isCooperative) {
            return false;
          }

          if (_isOpen24h && !s.isOpen24H) {
            return false;
          }

          if (!hasSearchQuery) return true;
          return s.searchName.contains(lowerSearchQuery);
        })
        .toList(growable: false);

    return _allFilteredStationsCache!;
  }

  /// Get stations filtered by search, fuel AND province (for List)
  /// When a city geo-filter is active it overrides province and instead shows
  /// all stations within _cityFilterRadiusKm of the geocoded point.
  List<GasStation> _filteredStationsCache = [];
  bool _isFiltering = false;
  bool get isFiltering => _isFiltering;

  List<GasStation> get filteredStations => _filteredStationsCache;

  Future<void> _updateFilteredStationsAsync() async {
    _invalidateAllFilteredStationsCache();
    if (_stations.isEmpty) return;
    _isFiltering = true;
    notifyListeners();

    List<GasStation> sourceList;
    if (hasCityFilter) {
      sourceList = _stations;
    } else if (_userPosition != null && _stations.isNotEmpty) {
      final primaryIds = {for (final s in _listStations) s.id};
      final foreignNearby = _stations.where((s) {
        if (primaryIds.contains(s.id)) return false;
        return _haversineKm(
              _userPosition!.latitude,
              _userPosition!.longitude,
              s.latitude,
              s.longitude,
            ) <=
            _searchRadiusKm;
      });
      sourceList = [..._listStations, ...foreignNearby];
    } else {
      sourceList = _listStations;
    }

    final String lowerSearchQuery = _searchQuery.isNotEmpty
        ? _searchQuery.toLowerCase()
        : '';

    try {
      _filteredStationsCache = await compute(_filterAndSortWorker, {
        'sourceList': sourceList,
        'hasCityFilter': hasCityFilter,
        'cityFilterLat': _cityFilterLat,
        'cityFilterLng': _cityFilterLng,
        'searchRadiusKm': _searchRadiusKm,
        'userLat': _userPosition?.latitude,
        'userLng': _userPosition?.longitude,
        'selectedFuelType': _selectedFuelType,
        'minPriceFilter': _minPriceFilter,
        'maxPriceFilter': _maxPriceFilter,
        'selectedBrands': _selectedBrands,
        'hideCooperatives': _hideCooperatives,
        'isOpen24h': _isOpen24h,
        'lowerSearchQuery': lowerSearchQuery,
        'hasSearchQuery': _searchQuery.isNotEmpty,
        'sortMode': _sortMode,
        'cachedPrices': _cachedDiscountedPrices,
      });
      updateLowHighThresholds();
    } catch (e, stack) {
      _logError('Error filtering stations', e, stack);
    } finally {
      _isFiltering = false;
      notifyListeners();
      _syncWidget();
    }
  }

  static List<GasStation> _filterAndSortWorker(Map<String, dynamic> args) {
    List<GasStation> sourceList = args['sourceList'];
    final bool hasCityFilter = args['hasCityFilter'];
    final double? cityFilterLat = args['cityFilterLat'];
    final double? cityFilterLng = args['cityFilterLng'];
    final double searchRadiusKm = args['searchRadiusKm'];
    final double? userLat = args['userLat'];
    final double? userLng = args['userLng'];
    final FuelType selectedFuelType = args['selectedFuelType'];
    final double? minPriceFilter = args['minPriceFilter'];
    final double? maxPriceFilter = args['maxPriceFilter'];
    final Set<String> selectedBrands = args['selectedBrands'];
    final bool hideCooperatives = args['hideCooperatives'];
    final bool isOpen24h = args['isOpen24h'];
    final String lowerSearchQuery = args['lowerSearchQuery'];
    final bool hasSearchQuery = args['hasSearchQuery'];
    final SortMode sortMode = args['sortMode'];
    final Map<String, double> cachedPrices = args['cachedPrices'];

    var filtered = sourceList.where((s) {
      if (!s.hasPrice(selectedFuelType)) return false;

      final price = s.getPrice(selectedFuelType);
      if (minPriceFilter != null && price != null && price < minPriceFilter) {
        return false;
      }
      if (maxPriceFilter != null && price != null && price > maxPriceFilter) {
        return false;
      }
      if (selectedBrands.isNotEmpty && !selectedBrands.contains(s.brand)) {
        return false;
      }
      if (hideCooperatives && s.isCooperative) return false;
      if (isOpen24h && !s.isOpen24H) return false;

      if (hasCityFilter) {
        final dist = _haversineKm(
          cityFilterLat!,
          cityFilterLng!,
          s.latitude,
          s.longitude,
        );
        if (dist > searchRadiusKm) return false;
      } else if (userLat != null && userLng != null) {
        final dist = _haversineKm(userLat, userLng, s.latitude, s.longitude);
        if (dist > searchRadiusKm) return false;
      }

      if (!hasSearchQuery) return true;
      return s.searchName.contains(lowerSearchQuery);
    }).toList();

    if (hasCityFilter || (userLat != null && userLng != null)) {
      if (hasCityFilter) {
        for (final s in filtered) {
          s.distanceKm = _haversineKm(
            cityFilterLat!,
            cityFilterLng!,
            s.latitude,
            s.longitude,
          );
        }
      } else if (userLat != null && userLng != null) {
        for (final s in filtered) {
          s.distanceKm = _haversineKm(
            userLat,
            userLng,
            s.latitude,
            s.longitude,
          );
        }
      }

      return _sortStationsWorker({
        'stations': filtered,
        'mode': sortMode,
        'fuelType': selectedFuelType,
        'cachedPrices': cachedPrices,
      });
    }

    return filtered;
  }

  /// Haversine distance in km between two lat/lng points
  static double _haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _toRad(double deg) => deg * pi / 180.0;

  // Helper set for province names
  Set<String> _visibleProvinceNames = {};

  /// Set search query with debounce (live name filter)
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      AnalyticsService.logFilterChanged('search_query', query);
      _searchQuery = query;
      _updateFilteredStationsAsync();
    });
  }

  /// Geocode [query] and apply a radius filter centred on the result.
  /// Returns an error string when the city is not found, null on success.
  Future<String?> searchByCity(String query) async {
    if (query.trim().isEmpty) return null;

    _isGeocodingLoading = true;
    _geocodingError = null;

    // Save current GPS context before context switching
    if (!hasCityFilter && _userPosition != null && _listStations.isNotEmpty) {
      _gpsCachedListStations = List.from(_listStations);
    }

    notifyListeners();

    final result = await _geocodingService.geocodeCity(query);

    if (result == null) {
      _isGeocodingLoading = false;
      _geocodingError = 'Ciudad no encontrada: "$query"';
      notifyListeners();
      return _geocodingError;
    }

    _cityFilterLat = result.lat;
    _cityFilterLng = result.lng;
    _cityFilterName = result.displayName;
    _isGeocodingLoading = false;
    _geocodingError = null;
    notifyListeners();

    // Automatically trigger fetch to detect country change and load local data
    await fetchStations();
    return null;
  }

  /// Clear the active city geo-filter.
  Future<void> clearCityFilter() async {
    _cityFilterLat = null;
    _cityFilterLng = null;
    _cityFilterName = null;
    _geocodingError = null;

    // 3. Search & Return (Instant Context Switching)
    // Snap back instantly using cached sorted data without re-fetching or re-computing
    if (_useLocation &&
        _userPosition != null &&
        _gpsCachedListStations != null) {
      _listStations = _gpsCachedListStations!;

      // Update the country if we changed it during the city search
      if (_listStations.isNotEmpty) {
        _selectedCountry = _listStations.first.country;
      }

      _gpsCachedListStations = null; // Clear cache after use
    } else if (_useLocation && _userPosition != null && _stations.isNotEmpty) {
      // Fallback if cache is empty
      final gpsCountry =
          Country.fromCoordinates(
            _userPosition!.latitude,
            _userPosition!.longitude,
          ) ??
          Country.spain;

      if (gpsCountry != _selectedCountry) {
        _selectedCountry = gpsCountry;
        _listStations = _stations
            .where((s) => s.country == _selectedCountry)
            .toList();
        fetchStations();
      }

      await _distanceService.calculateDistances(
        _stations,
        _userPosition!.latitude,
        _userPosition!.longitude,
      );
      await _sortListStationsAsync();
    } else {
      // If no user location is available, clear distances
      for (final s in _stations) {
        s.distanceKm = null;
      }
      await _sortListStationsAsync();
    }

    await _updateFilteredStationsAsync();
  }

  /// Apply a city filter directly from known coordinates (e.g. from autocomplete).
  /// Avoids re-geocoding when coordinates are already available.
  Future<void> applyCityFilterDirect({
    required double lat,
    required double lng,
    required String displayName,
  }) async {
    AnalyticsService.logFilterChanged('city_filter', displayName);
    // Save current GPS context before context switching
    if (!hasCityFilter && _userPosition != null && _listStations.isNotEmpty) {
      _gpsCachedListStations = List.from(_listStations);
    }

    _cityFilterLat = lat;
    _cityFilterLng = lng;
    _cityFilterName = displayName;
    // Keep current sort mode; don't force price (distance/combined now valid)
    _isGeocodingLoading = false;
    _geocodingError = null;
    notifyListeners();

    // Automatically trigger fetch to detect country change and load local data
    await fetchStations();
  }

  /// Set fuel type filter
  Future<void> setFuelType(FuelType fuelType) async {
    if (_selectedFuelType == fuelType) return;

    AnalyticsService.logFilterChanged('fuel_type', fuelType.name);
    _selectedFuelType = fuelType;
    _invalidateAllFilteredStationsCache();

    // Save to preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyFuelType, fuelType.name);

    notifyListeners();

    await _updateCachedPrices();
    await _sortListStationsAsync();
  }

  /// Set province filter
  void setProvince(String? provinceCode) {
    AnalyticsService.logFilterChanged('province', provinceCode);
    _selectedProvinceCode = provinceCode;
    notifyListeners();
  }

  /// Set sort mode
  Future<void> setSortMode(SortMode mode) async {
    if (_sortMode == mode) return;

    AnalyticsService.logFilterChanged('sort_mode', mode.name);
    _sortMode = mode;
    await _saveFiltersState();
    notifyListeners(); // Notify to update UI selection state

    // Sort List asynchronously
    await _sortListStationsAsync();
  }

  /// Toggle use of user location
  void setUseLocation(bool value) {
    _useLocation = value;
    if (!value) {
      _locationSubscription?.cancel();
    } else if (_userPosition != null) {
      _startLocationUpdates();
    }
    notifyListeners();
  }

  void _startLocationUpdates() {
    _locationSubscription?.cancel();
    try {
      final stream = _locationService.getPositionStream();
      if (stream == null) return;

      _locationSubscription = stream.listen(
        (Position position) async {
          _locationError = null;
          if (!_useLocation) return;
          if (!position.latitude.isFinite || !position.longitude.isFinite) {
            return;
          }

          _userPosition = position;
          _saveUserLocation();

          final detectedCountry =
              Country.fromCoordinates(position.latitude, position.longitude) ??
              Country.spain;

          bool shouldFetch = false;
          if (detectedCountry != _selectedCountry) {
            _selectedCountry = detectedCountry;
            _listStations = _stations
                .where((s) => s.country == _selectedCountry)
                .toList();
            shouldFetch = true;
          } else if (_selectedCountry.usesRegionalLoading) {
            final pCode = _provinceLookupService.getProvinceCodeFromCoordinates(
              position.latitude,
              position.longitude,
            );
            if (pCode != null) {
              final nearby = [
                pCode,
                ..._provinceLookupService.getNearbyProvinceCodes(pCode),
              ];
              final needsFetch = nearby.any(
                (code) => !_sessionNetworkFetchedProvinces.contains(code),
              );
              if (needsFetch || !_visibleProvinceCodes.contains(pCode)) {
                shouldFetch = true;
                _loadingState = _stations.isEmpty
                    ? LoadingState.loading
                    : LoadingState.syncing;
                notifyListeners();
              }
            }
          }

          // Check if user is near an unfetched border region
          if (!shouldFetch) {
            final borderRadiusKm = _searchRadiusKm.clamp(35.0, 100.0);
            for (final neighbor in _selectedCountry.landNeighbors) {
              if (neighbor == Country.spain) {
                final borderProvinces = _provinceLookupService
                    .getBorderProvincesWithinRadius(
                      position.latitude,
                      position.longitude,
                      borderRadiusKm,
                      _selectedCountry,
                    );
                if (borderProvinces.any(
                  (code) => !_sessionNetworkFetchedProvinces.contains(code),
                )) {
                  shouldFetch = true;
                  break;
                }
              } else if (!_sessionFetchedCountries.contains(neighbor)) {
                if (neighbor.distanceToBoundingBoxKm(
                      position.latitude,
                      position.longitude,
                    ) <=
                    borderRadiusKm) {
                  shouldFetch = true;
                  break;
                }
              }
            }
          }

          if (_stations.isNotEmpty) {
            await _distanceService.calculateDistances(
              _stations,
              position.latitude,
              position.longitude,
            );
            if (_sortMode == SortMode.distance ||
                _sortMode == SortMode.combined) {
              await _sortListStationsAsync();
            }
          }

          notifyListeners();

          if (shouldFetch) {
            await fetchStations();
          }
        },
        onError: (e) {
          if (e is LocationServiceDisabledException) {
            _locationError = _friendlyError(e);
            notifyListeners();
          }
        },
      );
    } catch (e) {
      if (e is LocationServiceDisabledException) {
        _locationError = _friendlyError(e);
        notifyListeners();
      }
    }
  }

  /// Get user's current location
  Future<bool> fetchUserLocation() async {
    try {
      _userPosition = await _locationService.getCurrentPosition();
      if (_userPosition != null &&
          (!_userPosition!.latitude.isFinite ||
              !_userPosition!.longitude.isFinite)) {
        _userPosition = null;
      }
    } on LocationServiceDisabledException catch (e) {
      _locationError = _friendlyError(e);
      notifyListeners();
      return false;
    }

    if (_userPosition != null) {
      _locationError = null;
      _useLocation = true;
      _saveUserLocation(); // Cache location

      // Re-detect country from real GPS — the cached/restored location may
      // have been from a previous session in a different country.
      final detectedCountry =
          Country.fromCoordinates(
            _userPosition!.latitude,
            _userPosition!.longitude,
          ) ??
          Country.spain;

      if (detectedCountry != _selectedCountry) {
        // Country changed: seed _listStations with whatever we already have
        // cached for the new country; fetchStations() will refresh it.
        _selectedCountry = detectedCountry;
        _listStations = _stations
            .where((s) => s.country == _selectedCountry)
            .toList();
      } else if (_selectedCountry.usesRegionalLoading) {
        // Still Spain — recalculate which provinces are near the new position.
        final pCode = _provinceLookupService.getProvinceCodeFromCoordinates(
          _userPosition!.latitude,
          _userPosition!.longitude,
        );
        if (pCode != null) {
          final nearby = [
            pCode,
            ..._provinceLookupService.getNearbyProvinceCodes(pCode),
          ];
          _visibleProvinceCodes = nearby.toSet();
          _visibleProvinceNames.clear();
          for (final code in nearby) {
            final pName = provincesCodes[code];
            if (pName != null) {
              _visibleProvinceNames.add(pName);
            } else {
              _visibleProvinceNames.add(code);
            }
          }
          _listVisibleProvinceNames = Set.from(_visibleProvinceNames);

          // Eagerly populate _stations from local DB for these nearby provinces if missing
          try {
            final cachedEntities = await _databaseService.getStationsInBounds(
              _userPosition!.latitude - 0.5,
              _userPosition!.latitude + 0.5,
              _userPosition!.longitude - 0.5,
              _userPosition!.longitude + 0.5,
            );
            if (cachedEntities.isNotEmpty) {
              final currentIds = _stations.map((s) => s.id).toSet();
              final newStations = cachedEntities
                  .where(
                    (e) =>
                        !currentIds.contains(e.ideess) &&
                        e.latitude.isFinite &&
                        e.longitude.isFinite,
                  )
                  .map((e) => e.toGasStation())
                  .toList();
              if (newStations.isNotEmpty) {
                _stations.addAll(newStations);
                _invalidateAllFilteredStationsCache();
              }
            }
          } catch (e) {
            debugPrint('Error pre-loading local DB stations for position: $e');
          }
        }
        await _updateListStationsAndSort();
      }

      if (_stations.isNotEmpty) {
        await _distanceService.calculateDistances(
          _stations,
          _userPosition!.latitude,
          _userPosition!.longitude,
        );
        if (_sortMode == SortMode.distance || _sortMode == SortMode.combined) {
          await _sortListStationsAsync();
        }
      }

      notifyListeners();
      _startLocationUpdates();
      return true;
    }
    return false;
  }

  /// Load stations from local DB
  Future<void> _loadFromDatabase() async {
    _loadingState = LoadingState.loading;

    notifyListeners();

    try {
      // Load preferences first
      final prefs = await SharedPreferences.getInstance();
      final savedFuelType = prefs.getString(_prefsKeyFuelType);
      if (savedFuelType != null) {
        // Find matching enum value
        try {
          _selectedFuelType = FuelType.values.firstWhere(
            (e) => e.name == savedFuelType,
            orElse: () => FuelType.gasolina95,
          );
        } catch (e) {
          debugPrint('Error parsing saved fuel type: $e');
        }
      }
      _isFuelTypeLoaded = true;
      notifyListeners();

      // Restore last known location to enable distance calcs immediately
      await _restoreUserLocation();

      final savedProvinces = prefs.getStringList(_prefsKeyVisibleProvinces);
      if (savedProvinces != null) {
        _visibleProvinceNames = savedProvinces.toSet();
      }

      final savedFavs = prefs.getStringList(_prefsKeyFavorites);
      if (savedFavs != null) {
        _favoriteStationIds = savedFavs.toSet();
      }

      // Restore filter states
      _hideCooperatives = prefs.getBool(_prefsKeyHideCooperatives) ?? false;
      _isOpen24h = prefs.getBool(_prefsKeyIsOpen24h) ?? false;
      _minPriceFilter = prefs.getDouble(_prefsKeyMinPriceFilter);
      _maxPriceFilter = prefs.getDouble(_prefsKeyMaxPriceFilter);
      _searchRadiusKm = prefs.getDouble(_prefsKeySearchRadiusKm) ?? 30.0;
      final savedBrands = prefs.getStringList(_prefsKeySelectedBrands);
      if (savedBrands != null) {
        _selectedBrands.addAll(savedBrands);
      }
      final savedSortMode = prefs.getString(_prefsKeySortMode);
      if (savedSortMode != null) {
        try {
          _sortMode = SortMode.values.firstWhere(
            (e) => e.name == savedSortMode,
            orElse: () => SortMode.combined,
          );
        } catch (e) {
          debugPrint('Error parsing saved sort mode: $e');
        }
      }

      // Auto-detect country from GPS; fall back to saved/Spain
      Country detectedCountry = Country.spain;
      if (_userPosition != null) {
        detectedCountry =
            Country.fromCoordinates(
              _userPosition!.latitude,
              _userPosition!.longitude,
            ) ??
            Country.spain;
      } else {
        final savedCountry = prefs.getString(_prefsKeyCountry);
        if (savedCountry != null) {
          detectedCountry = Country.fromCode(savedCountry) ?? Country.spain;
        }
      }
      _selectedCountry = detectedCountry;
      await prefs.setString(_prefsKeyCountry, detectedCountry.code);

      // Load all cached stations from DB (across all countries)
      final entities = await _databaseService.getAllStations();

      // Parse entities using compute to avoid blocking the UI thread during startup
      final List<GasStation> loadedStations = await compute(
        _mapEntitiesToStations,
        entities,
      );

      final prefService = await PreferencesService.getInstance();
      final DateTime now = DateTime.now();

      // Filter cached stations by cache age (< 24 hours)
      final List<GasStation> validCachedStations = [];
      for (final s in loadedStations) {
        final cacheKey = s.country.usesRegionalLoading
            ? s.province
            : s.country.code;
        var timestamp = prefService.getStationCacheTimestamp(cacheKey);
        timestamp ??= prefService.getStationCacheTimestamp('all');

        if (timestamp == null || now.difference(timestamp).inHours < 24) {
          validCachedStations.add(s);
        }
      }

      _stations = validCachedStations;

      if (_stations.isNotEmpty) {
        // Pre-populate loaded province codes & countries from valid cache for immediate Map/List rendering
        for (final s in _stations) {
          if (s.country == Country.spain) {
            final pCode = _provinceLookupService.getProvinceCodeFromCoordinates(
              s.latitude,
              s.longitude,
            );
            if (pCode != null) {
              _loadedProvinceCodes.add(pCode);
            }
          } else {
            _sessionFetchedCountries.add(s.country);
          }
        }

        await _updateCachedPrices();

        if (_userPosition != null) {
          await _distanceService.calculateDistances(
            _stations,
            _userPosition!.latitude,
            _userPosition!.longitude,
          );
        }

        // Initial logic to determine List content
        final cachedListIds = prefs.getStringList(_prefsKeyListStationIds);

        bool restoredFromCache = false;
        if (cachedListIds != null && cachedListIds.isNotEmpty) {
          final cachedSetIds = cachedListIds.toSet();
          var cachedStations = _stations
              .where((s) => cachedSetIds.contains(s.id))
              .toList();

          // For non-regional countries, filter cached stations to match
          // the detected country so stale IDs from a previous country
          // don't prevent foreign stations from appearing.
          if (!_selectedCountry.usesRegionalLoading) {
            cachedStations = cachedStations
                .where((s) => s.country == _selectedCountry)
                .toList();
          }

          if (cachedStations.isNotEmpty) {
            _listStations = cachedStations;
            _listVisibleProvinceNames = _listStations
                .map((s) => s.province)
                .toSet();

            // Sync global visible provinces if empty (first run fallback)
            if (_visibleProvinceNames.isEmpty) {
              _visibleProvinceNames = Set.from(_listVisibleProvinceNames);
            }

            // Sort the manually restored list
            await _sortListStationsAsync();
            restoredFromCache = true;
          }
        }

        if (!restoredFromCache) {
          // Fallback to province filter logic or bulk list logic depending on country type
          if (_selectedCountry.usesRegionalLoading) {
            _listVisibleProvinceNames = Set.from(_visibleProvinceNames);
            await _updateListStationsAndSort();
          } else {
            _listStations = _stations
                .where((s) => s.country == _selectedCountry)
                .toList();
            await _sortListStationsAsync();
          }
        }

        _loadingState = LoadingState.loaded;
        await _applyVerifiedCommunityPrices();
        _syncAndApplyCommunityPrices();
      } else {
        _loadingState = LoadingState.idle;
      }
    } catch (e, stack) {
      _logError('Error loading from database', e, stack);
      _errorMessage = _friendlyError(e);
      _loadingState = LoadingState.error;
    }
    notifyListeners();
  }

  static List<GasStation> _mapEntitiesToStations(List<StationEntity> entities) {
    return entities.map((e) => e.toGasStation()).toList();
  }

  int _initialLoadRequestId = 0;

  /// Optimized initial load strategy:
  /// 1. Render previously cached gas stations & cached position immediately from DB.
  /// 2. Concurrently fetch new GPS location and station network data.
  /// 3. Dynamically handle race conditions:
  ///    - If location arrives first and region/province changed: adapt & trigger fetch for new location.
  ///    - If data arrives first: render network stations; when location arrives later, adapt if region changed.
  Future<void> performOptimizedInitialLoad() async {
    // 1. Ensure local database restoration completes (cached stations & cached location ready)
    if (_dbLoadFuture != null) {
      await _dbLoadFuture;
    }

    final cachedPosition = _userPosition;
    final cachedProvinceCode = cachedPosition != null
        ? _provinceLookupService.getProvinceCodeFromCoordinates(
            cachedPosition.latitude,
            cachedPosition.longitude,
          )
        : null;

    final cachedCountry = cachedPosition != null
        ? Country.fromCoordinates(
                cachedPosition.latitude,
                cachedPosition.longitude,
              ) ??
              _selectedCountry
        : _selectedCountry;

    final int currentRequestId = ++_initialLoadRequestId;

    bool dataFinished = false;

    // Fire network stations fetch using cached location state
    final stationFuture = fetchStations()
        .then((_) {
          dataFinished = true;
        })
        .catchError((e) {
          dataFinished = true;
        });

    // Fire GPS location fetch in parallel
    final locationFuture = fetchUserLocation().then((hasLocation) async {
      if (currentRequestId != _initialLoadRequestId) return;

      final newPosition = _userPosition;
      if (newPosition == null) return;

      final newCountry =
          Country.fromCoordinates(
            newPosition.latitude,
            newPosition.longitude,
          ) ??
          _selectedCountry;

      final newProvinceCode = _provinceLookupService
          .getProvinceCodeFromCoordinates(
            newPosition.latitude,
            newPosition.longitude,
          );

      // Check if user's location shifted to a different province, country, moved > 15km,
      // or if user's current GPS province hasn't been fetched from network in this session yet.
      bool regionChanged = false;
      if (cachedPosition == null) {
        regionChanged = true;
      } else if (newCountry != cachedCountry) {
        regionChanged = true;
      } else if (cachedCountry.usesRegionalLoading &&
          newProvinceCode != null &&
          (newProvinceCode != cachedProvinceCode ||
              !_sessionNetworkFetchedProvinces.contains(newProvinceCode))) {
        regionChanged = true;
      } else {
        final distMoved = Geolocator.distanceBetween(
          cachedPosition.latitude,
          cachedPosition.longitude,
          newPosition.latitude,
          newPosition.longitude,
        );
        if (distMoved > 15000) {
          regionChanged = true;
        }
      }

      if (regionChanged) {
        if (kDebugMode) {
          debugPrint(
            'Initial load race: Location arrived ${dataFinished ? "after" : "before"} data, and region CHANGED ($cachedProvinceCode -> $newProvinceCode). Adapting fetch...',
          );
        }
        // Location arrived and region changed: trigger fetch for new location/region
        _initialLoadRequestId++;
        await fetchStations();
      } else {
        if (kDebugMode) {
          debugPrint(
            'Initial load race: Location arrived ${dataFinished ? "after" : "before"} data in SAME region. Recalculating distances...',
          );
        }
        // Location arrived in same region: update distances and re-sort list
        if (_stations.isNotEmpty) {
          await _distanceService.calculateDistances(
            _stations,
            newPosition.latitude,
            newPosition.longitude,
          );
          await _sortListStationsAsync();
          notifyListeners();
        }
      }
    });

    await Future.wait([stationFuture, locationFuture]);
  }

  int _fetchRequestId = 0;

  /// Fetch stations — dispatches to Spain's province-based flow
  /// or bulk loading for other countries.
  Future<void> fetchStations() async {
    _cancelRetryTimers();
    final int currentFetchId = ++_fetchRequestId;

    if (_dbLoadFuture != null) {
      await _dbLoadFuture;
    }

    final double? targetLat =
        _cityFilterLat ?? _userPosition?.latitude ?? _mapCenterLat;
    final double? targetLng =
        _cityFilterLng ?? _userPosition?.longitude ?? _mapCenterLng;

    // Detect target country: prioritize active city search result, then fallback to current selected country
    Country? targetCountry;

    if (targetLat != null && targetLng != null) {
      targetCountry = Country.fromCoordinates(targetLat, targetLng);
    }

    // Fallback to current selected country
    targetCountry ??= _selectedCountry;

    if (targetCountry != _selectedCountry) {
      _selectedCountry = targetCountry;
      // Refresh visible list with already cached stations for the new country
      _listStations = _stations
          .where((s) => s.country == _selectedCountry)
          .toList();
      notifyListeners();
    }

    // Primary country fetch
    final Future<void> primaryFetch = _selectedCountry == Country.spain
        ? _fetchSpainStations(currentFetchId)
        : _fetchBulkStations();

    // Cross-border load: If target location is near a border, load/fetch neighboring stations concurrently
    Future<void>? borderFetch;
    if (targetLat != null && targetLng != null) {
      borderFetch = _loadBorderStationsIfNeeded(
        targetLat,
        targetLng,
        _selectedCountry,
      );
    }

    await primaryFetch;
    if (borderFetch != null) {
      await borderFetch;
    }

    if (_loadingState == LoadingState.error) {
      _scheduleRetry();
    } else {
      _retryCount = 0;
      _syncAndApplyCommunityPrices();
    }
  }

  /// Detects whether [lat], [lng] is near a border with another country,
  /// and concurrently loads/fetches the neighboring country/province stations.
  Future<void> _loadBorderStationsIfNeeded(
    double lat,
    double lng,
    Country primaryCountry,
  ) async {
    final double borderRadiusKm = _searchRadiusKm.clamp(35.0, 100.0);
    final neighbors = primaryCountry.landNeighbors;
    if (neighbors.isEmpty) return;

    final List<Future<void>> borderTasks = [];

    for (final neighbor in neighbors) {
      if (neighbor == Country.spain) {
        // Primary country is France, Portugal, or Andorra, and Spain is nearby
        final borderProvinces = _provinceLookupService
            .getBorderProvincesWithinRadius(
              lat,
              lng,
              borderRadiusKm,
              primaryCountry,
            );
        if (borderProvinces.isNotEmpty) {
          borderTasks.add(() async {
            // 1. Eagerly load from local Isar DB if available
            try {
              final cached = await _databaseService.getStationsInBounds(
                lat - 1.0,
                lat + 1.0,
                lng - 1.0,
                lng + 1.0,
              );
              final spanishInBounds = cached
                  .where(
                    (e) =>
                        e.countryCode == 'ES' &&
                        e.latitude.isFinite &&
                        e.longitude.isFinite,
                  )
                  .map((e) => e.toGasStation())
                  .toList();
              if (spanishInBounds.isNotEmpty) {
                final currentIds = _stations.map((s) => s.id).toSet();
                final newOnes = spanishInBounds
                    .where((s) => !currentIds.contains(s.id))
                    .toList();
                if (newOnes.isNotEmpty) {
                  _stations.addAll(newOnes);
                  _invalidateAllFilteredStationsCache();
                  await _updateFilteredStationsAsync();
                }
              }
            } catch (e) {
              if (kDebugMode) {
                debugPrint('Error loading cached border Spain stations: $e');
              }
            }

            // 2. Network fetch for missing provinces
            final neededProvinces = borderProvinces
                .where(
                  (code) => !_sessionNetworkFetchedProvinces.contains(code),
                )
                .toList();
            if (neededProvinces.isNotEmpty) {
              try {
                final allProvinces = await _apiService.fetchProvinces();
                await _fetchAndSaveProvincesBatch(
                  neededProvinces,
                  allProvinces,
                );
                if (_userPosition != null) {
                  await _distanceService.calculateDistances(
                    _stations,
                    _userPosition!.latitude,
                    _userPosition!.longitude,
                  );
                }
                await _updateCachedPrices();
                await _updateFilteredStationsAsync();
              } catch (e) {
                if (kDebugMode) {
                  debugPrint('Error fetching border Spain provinces: $e');
                }
              }
            }
          }());
        }
      } else {
        // Bulk countries: Andorra, Portugal, France, Italy
        final dist = neighbor.distanceToBoundingBoxKm(lat, lng);
        if (dist <= borderRadiusKm) {
          borderTasks.add(() async {
            // 1. Eagerly load from local Isar DB if available
            try {
              final cachedEntities = await _databaseService
                  .getStationsByCountry(neighbor.code);
              if (cachedEntities.isNotEmpty) {
                final currentIds = _stations.map((s) => s.id).toSet();
                final newOnes = cachedEntities
                    .where(
                      (e) =>
                          !currentIds.contains(e.ideess) &&
                          e.latitude.isFinite &&
                          e.longitude.isFinite,
                    )
                    .map((e) => e.toGasStation())
                    .toList();
                if (newOnes.isNotEmpty) {
                  _stations.addAll(newOnes);
                  _invalidateAllFilteredStationsCache();
                  if (_userPosition != null) {
                    await _distanceService.calculateDistances(
                      _stations,
                      _userPosition!.latitude,
                      _userPosition!.longitude,
                    );
                  }
                  await _updateCachedPrices();
                  await _updateFilteredStationsAsync();
                }
              }
            } catch (e) {
              if (kDebugMode) {
                debugPrint(
                  'Error loading cached border stations for ${neighbor.code}: $e',
                );
              }
            }

            // 2. Network fetch if not yet fetched in this session
            if (!_sessionFetchedCountries.contains(neighbor)) {
              final adapter = _adapters[neighbor];
              if (adapter != null) {
                try {
                  await _fetchBulkStations(adapter: adapter);
                } catch (e) {
                  if (kDebugMode) {
                    debugPrint(
                      'Error fetching border bulk stations for ${neighbor.code}: $e',
                    );
                  }
                }
              }
            }
          }());
        }
      }
    }

    if (borderTasks.isNotEmpty) {
      await Future.wait(borderTasks);
    }
  }

  /// Update the active country based on coordinates (e.g. map center).
  /// If the country changes, it triggers a new fetch.
  Future<void> updateCountryFromCoordinates(double lat, double lng) async {
    _mapCenterLat = lat;
    _mapCenterLng = lng;

    final country = Country.fromCoordinates(lat, lng);
    bool shouldFetch = false;

    if (country != null && country != _selectedCountry) {
      if (kDebugMode) {
        debugPrint('Country change detected from coordinates: ${country.code}');
      }
      _selectedCountry = country;
      _listStations = _stations
          .where((s) => s.country == _selectedCountry)
          .toList();
      notifyListeners();
      shouldFetch = true;
    }

    if (shouldFetch) {
      await fetchStations();
    }
  }

  /// Bulk fetch for a single country adapter.
  /// Updates the shared station list and DB cache, then re-sorts.
  Future<void> _fetchBulkStations({FuelApiAdapter? adapter}) async {
    adapter ??= _adapters[_selectedCountry];
    if (adapter == null) return;

    if (kDebugMode) {
      debugPrint('Fetching bulk stations for ${adapter.country.code}...');
    }

    _sessionFetchedCountries.add(adapter.country);

    final isPrimary = adapter.country == _selectedCountry;

    if (isPrimary) {
      if (_stations.isEmpty) {
        _loadingState = LoadingState.loading;
      } else {
        _loadingState = LoadingState.syncing;
      }
      _errorMessage = null;
      notifyListeners();
    }

    try {
      var stations = await adapter.fetchAllStations();
      stations = stations
          .where((s) => s.latitude.isFinite && s.longitude.isFinite)
          .toList();

      // Persist to DB
      final List<StationEntity> entities = stations
          .map((s) => StationEntity.fromGasStation(s))
          .toList();
      await _databaseService.saveStationsForCountry(
        adapter.country.code,
        entities,
      );

      final prefService = await PreferencesService.getInstance();
      final now = DateTime.now();
      await prefService.setStationCacheTimestamp('all', now);
      await prefService.setStationCacheTimestamp(adapter.country.code, now);

      // Merge into shared station list (remove old entries for this country, add new)
      _stations.removeWhere((s) => s.country == adapter!.country);
      _stations.addAll(stations);
      _invalidateAllFilteredStationsCache();

      if (_userPosition != null) {
        await _distanceService.calculateDistances(
          _stations,
          _userPosition!.latitude,
          _userPosition!.longitude,
        );
      } else if (_cityFilterLat != null && _cityFilterLng != null) {
        await _distanceService.calculateDistances(
          _stations,
          _cityFilterLat!,
          _cityFilterLng!,
        );
      }

      if (isPrimary) {
        final foreignNearby = _stations.where((s) {
          if (s.country == adapter!.country) return false;
          if (_userPosition != null) {
            return _haversineKm(
                  _userPosition!.latitude,
                  _userPosition!.longitude,
                  s.latitude,
                  s.longitude,
                ) <=
                _searchRadiusKm;
          }
          if (hasCityFilter) {
            return _haversineKm(
                  _cityFilterLat!,
                  _cityFilterLng!,
                  s.latitude,
                  s.longitude,
                ) <=
                _searchRadiusKm;
          }
          return false;
        });

        _listStations = [
          ..._stations.where((s) => s.country == adapter!.country),
          ...foreignNearby,
        ];
        await _updateCachedPrices();
        await _sortListStationsAsync();
        _loadingState = LoadingState.loaded;
        notifyListeners();
      } else {
        // Background update (e.g. border country loaded): refresh list and sort without blocking UI
        if (_selectedCountry.usesRegionalLoading) {
          await _updateListStationsAndSort();
        } else {
          final foreignNearby = _stations.where((s) {
            if (s.country == _selectedCountry) return false;
            if (_userPosition != null) {
              return _haversineKm(
                    _userPosition!.latitude,
                    _userPosition!.longitude,
                    s.latitude,
                    s.longitude,
                  ) <=
                  _searchRadiusKm;
            }
            if (hasCityFilter) {
              return _haversineKm(
                    _cityFilterLat!,
                    _cityFilterLng!,
                    s.latitude,
                    s.longitude,
                  ) <=
                  _searchRadiusKm;
            }
            return false;
          });

          _listStations = [
            ..._stations.where((s) => s.country == _selectedCountry),
            ...foreignNearby,
          ];
          await _sortListStationsAsync();
        }
        _updateCachedPrices().then((_) {
          _sortListStationsAsync();
        });
        notifyListeners();
      }
    } catch (e, stack) {
      _logError('Bulk fetch error (${adapter.country.code})', e, stack);
      if (isPrimary) {
        _errorMessage = _friendlyError(e);
        _loadingState = LoadingState.error;
        notifyListeners();
      }
    }
  }

  /// Spain-specific fetch: province-by-province optimized strategy.
  Future<void> _fetchSpainStations([int? fetchId]) async {
    if (kDebugMode) {
      debugPrint('Fetching stations for Spain (regional)...');
    }
    if (_stations.isEmpty) {
      _loadingState = LoadingState.loading;
    } else {
      _loadingState = LoadingState.syncing;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final allProvinces = await _apiService.fetchProvinces();

      // --- 1. Identify Target Provinces based on MAP CENTER / CACHED / CURRENT position ---
      String? targetProvinceCode;

      if (_cityFilterLat != null && _cityFilterLng != null) {
        targetProvinceCode = _provinceLookupService
            .getProvinceCodeFromCoordinates(_cityFilterLat!, _cityFilterLng!);
      } else if (_mapCenterLat != null && _mapCenterLng != null) {
        targetProvinceCode = _provinceLookupService
            .getProvinceCodeFromCoordinates(_mapCenterLat!, _mapCenterLng!);
      } else if (_userPosition != null) {
        targetProvinceCode = _provinceLookupService
            .getProvinceCodeFromCoordinates(
              _userPosition!.latitude,
              _userPosition!.longitude,
            );
      }

      List<String> nearbyProvinceCodes = [];
      if (targetProvinceCode != null) {
        nearbyProvinceCodes = [
          targetProvinceCode,
          ..._provinceLookupService.getNearbyProvinceCodes(targetProvinceCode),
        ];
      } else if (_visibleProvinceCodes.isNotEmpty) {
        nearbyProvinceCodes = _visibleProvinceCodes.toList();
      } else if (_visibleProvinceNames.isNotEmpty) {
        // Recover codes from saved names
        for (final name in _visibleProvinceNames) {
          final code = _provinceLookupService.getProvinceCodeFromName(name);
          if (code != null) {
            nearbyProvinceCodes.add(code);
          } else {
            final p = allProvinces.firstWhere(
              (p) => p.name.toLowerCase() == name.toLowerCase(),
              orElse: () => Province(id: '', name: ''),
            );
            if (p.id.isNotEmpty) nearbyProvinceCodes.add(p.id);
          }
        }
      }

      // --- 2. Fire GPS location fetch in parallel ---
      final locationFuture = (_useLocation && _userPosition == null)
          ? fetchUserLocation()
          : Future.value(true);

      // --- 3. Process nearby/cached provinces immediately ---
      if (nearbyProvinceCodes.isNotEmpty) {
        await _fetchAndSaveProvincesBatch(nearbyProvinceCodes, allProvinces);
      }

      // --- 4. Await Real GPS and Check if course correction is needed ---
      await locationFuture;

      if (fetchId != null && fetchId != _fetchRequestId) {
        if (kDebugMode) {
          debugPrint(
            'Aborting stale Spain fetch request ($fetchId vs $_fetchRequestId)',
          );
        }
        return;
      }

      // Course correct to real GPS if map center/city filter isn't overriding
      if (_userPosition != null &&
          _cityFilterLat == null &&
          _mapCenterLat == null) {
        final realProvinceCode = _provinceLookupService
            .getProvinceCodeFromCoordinates(
              _userPosition!.latitude,
              _userPosition!.longitude,
            );

        if (realProvinceCode != null) {
          final realNearby = [
            realProvinceCode,
            ..._provinceLookupService.getNearbyProvinceCodes(realProvinceCode),
          ];

          final needsFetch = realNearby.any(
            (code) => !_sessionNetworkFetchedProvinces.contains(code),
          );

          if (needsFetch || !nearbyProvinceCodes.contains(realProvinceCode)) {
            nearbyProvinceCodes = realNearby;
            _loadingState = _stations.isEmpty
                ? LoadingState.loading
                : LoadingState.syncing;
            notifyListeners();
            await _fetchAndSaveProvincesBatch(
              nearbyProvinceCodes,
              allProvinces,
              forceNetwork: true,
            );
          }
        }
      }

      // If we STILL don't have any province codes (e.g. first launch, no GPS, map not loaded)
      // fallback to a default province (Madrid - '28') so the list isn't empty.
      if (nearbyProvinceCodes.isEmpty) {
        nearbyProvinceCodes = [
          '28',
          ..._provinceLookupService.getNearbyProvinceCodes('28'),
        ];
        await _fetchAndSaveProvincesBatch(nearbyProvinceCodes, allProvinces);
      }

      // Update visible province names for list filtering based on the final nearby codes
      _visibleProvinceCodes = nearbyProvinceCodes.toSet();
      _visibleProvinceNames.clear();
      for (final code in nearbyProvinceCodes) {
        final p = allProvinces.firstWhere(
          (p) => p.id == code,
          orElse: () => Province(id: code, name: ''),
        );
        if (p.name.isNotEmpty) {
          _visibleProvinceNames.add(p.name);
        }
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _prefsKeyVisibleProvinces,
        _visibleProvinceNames.toList(),
      );
      _listVisibleProvinceNames = Set.from(_visibleProvinceNames);

      // Final sort of immediate nearby stations
      if (_userPosition != null) {
        await _distanceService.calculateDistances(
          _stations,
          _userPosition!.latitude,
          _userPosition!.longitude,
        );
      }
      await _updateListStationsAndSort();

      _loadingState = LoadingState.loaded;
      notifyListeners();

      // --- 5. Background Fetch: Favorites, then everything else for the map ---
      _scheduleFullBackgroundFetch(allProvinces, nearbyProvinceCodes);
    } catch (e, stack) {
      _logError('Fetch error', e, stack);
      _errorMessage = _friendlyError(e);
      _loadingState = LoadingState.error;
      notifyListeners();
    }
  }

  /// Helper to fetch and save a batch of provinces.
  Future<void> _fetchAndSaveProvincesBatch(
    List<String> codes,
    List<Province> allProvinces, {
    bool forceNetwork = false,
  }) async {
    // 1. Filter out already loaded/session-fetched provinces
    final codesToFetch = codes.where((code) {
      if (forceNetwork) {
        return !_sessionNetworkFetchedProvinces.contains(code);
      }
      return !_loadedProvinceCodes.contains(code) ||
          !_sessionNetworkFetchedProvinces.contains(code);
    }).toList();
    if (codesToFetch.isEmpty) return;

    // 2. Fetch all required provinces concurrently
    final fetchFutures = codesToFetch.map((provinceCode) async {
      final provinceName = allProvinces
          .firstWhere(
            (p) => p.id == provinceCode,
            orElse: () => Province(id: provinceCode, name: provinceCode),
          )
          .name;

      try {
        var stations = await _apiService.fetchStationsByProvince(provinceCode);
        stations = stations
            .where((s) => s.latitude.isFinite && s.longitude.isFinite)
            .toList();

        final List<StationEntity> entities = stations
            .map((s) => StationEntity.fromGasStation(s))
            .toList();

        return {
          'code': provinceCode,
          'name': provinceName,
          'entities': entities,
          'stations': stations,
          'error': null,
        };
      } catch (e, stack) {
        _logError('Error loading province $provinceName', e, stack);
        return {
          'code': provinceCode,
          'name': provinceName,
          'entities': <StationEntity>[],
          'stations': <GasStation>[],
          'error': e,
        };
      }
    });

    final results = await Future.wait(fetchFutures);

    // 3. Save successful fetches to the database in a single transaction
    bool hasUpdates = false;
    final Map<String, List<StationEntity>> stationsByProvince = {};
    final List<String> loadedCodes = [];
    final List<GasStation> newStations = [];

    for (final result in results) {
      if (result['error'] != null) {
        continue; // Swallow errors gracefully as before
      }

      final entities = result['entities'] as List<StationEntity>;
      final stations = result['stations'] as List<GasStation>;
      final provinceName = result['name'] as String;
      final provinceCode = result['code'] as String;

      stationsByProvince[provinceName] = entities;
      newStations.addAll(stations);
      loadedCodes.add(provinceCode);
      hasUpdates = true;
    }

    if (hasUpdates) {
      await _databaseService.saveStationsForProvinces(stationsByProvince);
      _loadedProvinceCodes.addAll(loadedCodes);
      _sessionNetworkFetchedProvinces.addAll(loadedCodes);

      final prefService = await PreferencesService.getInstance();
      final now = DateTime.now();
      await prefService.setStationCacheTimestamp('all', now);
      for (final pName in stationsByProvince.keys) {
        await prefService.setStationCacheTimestamp(pName, now);
      }
      for (final pCode in loadedCodes) {
        await prefService.setStationCacheTimestamp(pCode, now);
      }
    }

    // 4. Update in-memory list and recalculate distances exactly once (if any updates occurred)
    if (hasUpdates) {
      final provinceNames = stationsByProvince.keys.toSet();
      _stations.removeWhere((s) => provinceNames.contains(s.province));
      _stations.addAll(newStations);
      _invalidateAllFilteredStationsCache();

      if (_userPosition != null) {
        await _distanceService.calculateDistances(
          newStations,
          _userPosition!.latitude,
          _userPosition!.longitude,
        );
      }

      notifyListeners(); // Keep UI updated incrementally
      _updateCachedPrices().then((_) {
        notifyListeners();
      });
    }
  }

  /// Schedules fetching of favorite stations' provinces, followed by all other provinces.
  void _scheduleFullBackgroundFetch(
    List<Province> allProvinces,
    List<String> alreadyFetchedCodes,
  ) async {
    final alreadyFetchedSet = alreadyFetchedCodes.toSet();

    // 1. Prioritize provinces containing favorite stations
    // Optimization: Single-pass filter over _stations is O(N) compared to O(M*N)
    final Set<String> favoriteProvinceNames = _stations
        .where((s) => _favoriteStationIds.contains(s.id))
        .map((s) => s.province)
        .where((name) => name.isNotEmpty)
        .toSet();

    final List<String> favoriteProvinceCodes = allProvinces
        .where(
          (p) =>
              favoriteProvinceNames.contains(p.name) &&
              !alreadyFetchedSet.contains(p.id),
        )
        .map((p) => p.id)
        .toList();

    // Fetch favorites first
    if (favoriteProvinceCodes.isNotEmpty) {
      await _fetchAndSaveProvincesBatch(favoriteProvinceCodes, allProvinces);
    }

    // NOTE: We no longer fetch all provinces in the background here.
    // Provinces will be fetched dynamically on-demand when the map pans to them
    // via updateCountryFromCoordinates() which triggers shouldFetch = true.
  }

  /// Update _listStations by filtering _stations using _listVisibleProvinceNames
  /// AND sorting it according to current settings.
  Future<void> _updateListStationsAndSort() async {
    if (_listVisibleProvinceNames.isEmpty) {
      // If we don't have visible provinces set, we might default to all or none.
      // Better to default to none or wait.
      // But if user has data but no GPS, maybe show everything?
      // User request: "List mode must function isolated... province only".
      // So if no province selected/known, show nothing or cached province.

      // If we have saved provinces, we used them. If empty, maybe empty list.
      if (_stations.isNotEmpty && _visibleProvinceNames.isNotEmpty) {
        _listVisibleProvinceNames = Set.from(_visibleProvinceNames);
      }
    }

    // Robust Province Filtering using province codes and normalized strings
    final Set<String> visibleCodes = {};
    final Set<String> visibleNormNames = {};
    for (final name in _listVisibleProvinceNames) {
      final code = _provinceLookupService.getProvinceCodeFromName(name);
      if (code != null) visibleCodes.add(code);
      visibleNormNames.add(ProvinceLookupService.normalizeProvinceName(name));
    }

    final filtered = _stations.where((s) {
      if (s.country != Country.spain) {
        if (_userPosition != null) {
          return _haversineKm(
                _userPosition!.latitude,
                _userPosition!.longitude,
                s.latitude,
                s.longitude,
              ) <=
              _searchRadiusKm;
        }
        if (hasCityFilter) {
          return _haversineKm(
                _cityFilterLat!,
                _cityFilterLng!,
                s.latitude,
                s.longitude,
              ) <=
              _searchRadiusKm;
        }
        return false;
      }

      // 1. Direct province code check
      final sCode =
          _provinceLookupService.getProvinceCodeFromName(s.province) ??
          _provinceLookupService.getProvinceCodeFromCoordinates(
            s.latitude,
            s.longitude,
          );

      if (sCode != null && visibleCodes.contains(sCode)) {
        return true;
      }

      // 2. Name check (exact or normalized)
      if (_listVisibleProvinceNames.contains(s.province)) return true;
      final normSProvince = ProvinceLookupService.normalizeProvinceName(
        s.province,
      );
      if (visibleNormNames.contains(normSProvince)) return true;

      return false;
    }).toList();

    // Sort this specific list and update _listStations atomically
    await _sortListStationsAsync(stationsToProcess: filtered);

    // Save state
    _saveListState();
  }

  /// Save the current list of station IDs to persistent storage
  Future<void> _saveListState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = _listStations.map((s) => s.id).toList();
      await prefs.setStringList(_prefsKeyListStationIds, ids);
    } catch (e, stack) {
      _logError('Error saving list state', e, stack);
    }
  }

  /// Save user location to persistent storage
  Future<void> _saveUserLocation() async {
    if (_userPosition == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setDouble(_prefsKeyLastLat, _userPosition!.latitude),
        prefs.setDouble(_prefsKeyLastLng, _userPosition!.longitude),
      ]);
    } catch (e, stack) {
      _logError('Error saving location', e, stack);
    }
  }

  /// Save filters state to persistent storage
  Future<void> _saveFiltersState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setBool(_prefsKeyHideCooperatives, _hideCooperatives),
        prefs.setBool(_prefsKeyIsOpen24h, _isOpen24h),
        _minPriceFilter != null
            ? prefs.setDouble(_prefsKeyMinPriceFilter, _minPriceFilter!)
            : prefs.remove(_prefsKeyMinPriceFilter),
        _maxPriceFilter != null
            ? prefs.setDouble(_prefsKeyMaxPriceFilter, _maxPriceFilter!)
            : prefs.remove(_prefsKeyMaxPriceFilter),
        prefs.setDouble(_prefsKeySearchRadiusKm, _searchRadiusKm),
        prefs.setStringList(_prefsKeySelectedBrands, _selectedBrands.toList()),
        prefs.setString(_prefsKeySortMode, _sortMode.name),
      ]);
    } catch (e, stack) {
      _logError('Error saving filters state', e, stack);
    }
  }

  /// Restore user location from persistent storage
  Future<void> _restoreUserLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_prefsKeyLastLat);
      final lng = prefs.getDouble(_prefsKeyLastLng);

      if (lat != null && lng != null) {
        _userPosition = Position(
          latitude: lat,
          longitude: lng,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        _useLocation = true;
      }
    } catch (e, stack) {
      _logError('Error restoring location', e, stack);
    }
  }

  /// Sort the LIST stations asynchronously using Isolate
  /// [stationsToProcess]: Optional list to sort. If null, uses current [_listStations].
  Future<void> _sortListStationsAsync({
    List<GasStation>? stationsToProcess,
  }) async {
    // Use provided list or current list
    final listToSort = stationsToProcess ?? _listStations;

    try {
      // Use compute to run in background isolate
      // We pass listToSort (snapshot) to sort.
      final sorted = await compute(_sortStationsWorker, {
        'cachedPrices': _cachedDiscountedPrices,
        'stations': listToSort,
        'mode': _sortMode,
        'fuelType': _selectedFuelType,
      });

      _listStations = sorted;

      // Save state after sort (order changes) or anytime list changes
      _saveListState();
    } catch (e, stack) {
      _logError('Sort error', e, stack);
    }

    await _updateFilteredStationsAsync();
  }

  // Obsolete: _sortStationsAsync (Global) - We now use _sortListStationsAsync
  // Keeping _sortStationsWorker as it is independent.

  /// Static worker function for Isolate
  static List<GasStation> _sortStationsWorker(Map<String, dynamic> args) {
    final List<GasStation> stations = List<GasStation>.from(args['stations']);
    final SortMode mode = args['mode'];
    final FuelType fuelType = args['fuelType'];
    final Map<String, double> cachedPrices = args['cachedPrices'] ?? {};

    if (stations.isEmpty) return stations;

    // Performance optimization: Using a parallel array sorting strategy with Float64List.
    // Instead of allocating `stations.length` wrapper objects (_SortItem), we store scores
    // in an unboxed contiguous array and sort a parallel array of indices.
    // This provides zero-allocation sorting (avoiding GC overhead) and reduces
    // synchronous execution time for large lists (e.g., thousands of stations).
    final length = stations.length;
    final scores = Float64List(length);
    final indices = List<int>.generate(length, (i) => i, growable: false);

    switch (mode) {
      case SortMode.price:
        for (int i = 0; i < length; i++) {
          final s = stations[i];
          scores[i] =
              cachedPrices[s.id] ?? (s.getPrice(fuelType) ?? double.infinity);
        }
        break;

      case SortMode.distance:
        for (int i = 0; i < length; i++) {
          scores[i] = stations[i].distanceKm ?? double.infinity;
        }
        break;

      case SortMode.combined:
        // Combined logic inside isolate
        bool hasPrices = false;
        bool hasDistances = false;
        double minPrice = double.infinity;
        double maxPrice = double.negativeInfinity;
        double maxDistFallback = double.negativeInfinity;

        final prices = List<double?>.generate(
          length,
          (i) => null,
          growable: false,
        );

        for (int i = 0; i < length; i++) {
          final s = stations[i];
          final price = cachedPrices[s.id] ?? s.getPrice(fuelType);
          prices[i] = price;

          if (price != null) {
            hasPrices = true;
            if (price < minPrice) {
              minPrice = price;
            }
            if (price > maxPrice) {
              maxPrice = price;
            }
          }

          final dist = s.distanceKm;
          if (dist != null) {
            hasDistances = true;
            if (dist > maxDistFallback) {
              maxDistFallback = dist;
            }
          }
        }

        if (!hasPrices || !hasDistances) {
          // Fallback to price sort
          for (int i = 0; i < length; i++) {
            scores[i] = prices[i] ?? double.infinity;
          }
        } else {
          // We use a fixed reference distance (e.g. 50km) to ensure local differences
          // are significant and not compressed by far-away outliers.
          const referenceMaxDistance = 50.0;

          // Prioritize distance more heavily
          const priceWeight = 0.50;
          const distanceWeight = 0.50;
          final priceRange = maxPrice - minPrice + 0.001;

          for (int i = 0; i < length; i++) {
            final s = stations[i];
            final price = prices[i] ?? maxPrice;
            final dist = s.distanceKm ?? maxDistFallback;

            final normPrice = (price - minPrice) / priceRange;
            final normDist =
                dist.clamp(0.0, referenceMaxDistance) / referenceMaxDistance;

            scores[i] = (normPrice * priceWeight) + (normDist * distanceWeight);
          }
        }
        break;
    }

    if (mode == SortMode.price) {
      indices.sort((a, b) {
        final cmp = scores[a].compareTo(scores[b]);
        if (cmp != 0) return cmp;
        final distA = stations[a].distanceKm ?? double.infinity;
        final distB = stations[b].distanceKm ?? double.infinity;
        return distA.compareTo(distB);
      });
    } else {
      indices.sort((a, b) => scores[a].compareTo(scores[b]));
    }

    final sortedStations = List<GasStation>.generate(
      length,
      (i) => stations[indices[i]],
      growable: false,
    );
    for (int i = 0; i < length; i++) {
      stations[i] = sortedStations[i];
    }

    return stations;
  }

  /// Maximum number of markers to display on the map simultaneously.
  /// Beyond this threshold, markers overlap into an unreadable clutter
  /// and cause significant frame drops / ANR in MarkerLayer.
  static const int maxMapMarkers = 75;

  /// Get stations optimized for the map viewport (grid clustering)
  /// Returns a subset of stations based on zoom level and bounds
  List<GasStation> getStationsForMap({
    required LatLngBounds bounds,
    required double zoom,
  }) {
    final sourceList = allFilteredStations; // Use cached list

    if (_searchQuery.isNotEmpty) {
      if (sourceList.length <= maxMapMarkers) return sourceList;
    }

    // Adaptive padding based on viewport span (10% of span, clamped to 0.005° - 0.04°)
    // Avoids grabbing hundreds of stations 20km outside the visible screen at high zoom
    final latSpan = (bounds.north - bounds.south).abs();
    final lngSpan = (bounds.east - bounds.west).abs();
    final padLat = (latSpan * 0.1).clamp(0.005, 0.04);
    final padLng = (lngSpan * 0.1).clamp(0.005, 0.04);
    final minLat = bounds.south - padLat;
    final maxLat = bounds.north + padLat;
    final minLng = bounds.west - padLng;
    final maxLng = bounds.east + padLng;

    // 1. Filter by bounds first to drastically reduce items to process
    final List<GasStation> inBoundsStations = [];
    for (final s in sourceList) {
      if (s.latitude >= minLat &&
          s.latitude <= maxLat &&
          s.longitude >= minLng &&
          s.longitude <= maxLng) {
        inBoundsStations.add(s);
      }
    }

    // 2. High zoom (neighborhood / street level): show individual stations up to maxMapMarkers
    if (zoom >= 14.5) {
      if (inBoundsStations.length <= maxMapMarkers) {
        return inBoundsStations;
      }
      // If there are more than maxMapMarkers in dense cities, keep the cheapest
      inBoundsStations.sort((a, b) {
        final pa =
            _cachedDiscountedPrices[a.id] ??
            (a.getPrice(_selectedFuelType) ?? double.infinity);
        final pb =
            _cachedDiscountedPrices[b.id] ??
            (b.getPrice(_selectedFuelType) ?? double.infinity);
        return pa.compareTo(pb);
      });
      return inBoundsStations.sublist(0, maxMapMarkers);
    }

    // 3. For zoom < 14.5, apply grid-based clustering
    final double gridSize = 240.0 / pow(2, zoom);
    final int maxPerCell = max(1, ((zoom - 5) / 3).floor() + 1);

    final Map<int, List<GasStation>> grid = {};

    for (final s in inBoundsStations) {
      final int latKey = ((s.latitude + 90.0) / gridSize).floor();
      final int lngKey = ((s.longitude + 180.0) / gridSize).floor();
      final int key = latKey * 1000000 + lngKey;

      List<GasStation>? cell = grid[key];
      if (cell == null) {
        cell = [];
        grid[key] = cell;
      }
      cell.add(s);
    }

    final List<GasStation> result = [];

    for (final stationsInCell in grid.values) {
      if (stationsInCell.length <= maxPerCell) {
        result.addAll(stationsInCell);
      } else {
        // Find top N cheapest stations in cell
        final List<(GasStation, double)> topK = [];

        for (final s in stationsInCell) {
          final basePrice = s.getPrice(_selectedFuelType);
          final pS =
              _cachedDiscountedPrices[s.id] ?? (basePrice ?? double.infinity);

          if (topK.length < maxPerCell) {
            topK.add((s, pS));
            if (topK.length == maxPerCell) {
              topK.sort((a, b) => a.$2.compareTo(b.$2));
            }
          } else {
            if (pS < topK.last.$2) {
              topK.removeLast();
              int insertIdx = topK.length;
              for (int i = 0; i < topK.length; i++) {
                if (pS < topK[i].$2) {
                  insertIdx = i;
                  break;
                }
              }
              topK.insert(insertIdx, (s, pS));
            }
          }
        }

        for (final item in topK) {
          result.add(item.$1);
        }
      }
    }

    // Safety hard cap on the clustered result
    if (result.length > maxMapMarkers) {
      result.sort((a, b) {
        final pa =
            _cachedDiscountedPrices[a.id] ??
            (a.getPrice(_selectedFuelType) ?? double.infinity);
        final pb =
            _cachedDiscountedPrices[b.id] ??
            (b.getPrice(_selectedFuelType) ?? double.infinity);
        return pa.compareTo(pb);
      });
      return result.sublist(0, maxMapMarkers);
    }

    return result;
  }

  Timer? _bgLoadTimer;
  bool _isBackgroundLoading = false;

  /// Public schedule method called when the map camera settles (debounced).
  /// Never invoked inside build() to prevent rebuild cascades.
  void scheduleMapDataCheck(LatLngBounds bounds) {
    if (_bgLoadTimer?.isActive ?? false) return;

    // Debounce to avoid checking on every frame/pan
    _bgLoadTimer = Timer(const Duration(milliseconds: 600), () {
      _checkAndLoadMapData(bounds);
    });
  }

  Future<void> _checkAndLoadMapData(LatLngBounds bounds) async {
    if (_isBackgroundLoading) return;

    final visibleProvinces = _provinceLookupService.getProvincesInBounds(
      bounds.south,
      bounds.north,
      bounds.west,
      bounds.east,
    );

    final missingProvinces = visibleProvinces
        .where((code) => !_loadedProvinceCodes.contains(code))
        .toList();

    final List<Country> missingCountries = [];
    for (final c in Country.values) {
      if (c.usesRegionalLoading) continue; // Spain handles provinces
      if (!_sessionFetchedCountries.contains(c) &&
          c.intersectsBounds(
            bounds.south,
            bounds.north,
            bounds.west,
            bounds.east,
          )) {
        missingCountries.add(c);
      }
    }

    if (missingProvinces.isEmpty && missingCountries.isEmpty) return;

    _isBackgroundLoading = true;

    try {
      // 1. Map Exploration: Bounding box query from Isar first
      // Update UI state without redundant network calls if Isar already has data
      final cachedEntities = await _databaseService.getStationsInBounds(
        bounds.south,
        bounds.north,
        bounds.west,
        bounds.east,
      );

      bool loadedFromCache = false;
      if (cachedEntities.isNotEmpty) {
        final currentIds = _stations.map((s) => s.id).toSet();

        final newEntities = cachedEntities
            .where(
              (e) =>
                  !currentIds.contains(e.ideess) &&
                  e.latitude.isFinite &&
                  e.longitude.isFinite,
            )
            .toList();
        if (newEntities.isNotEmpty) {
          _stations.addAll(newEntities.map((e) => e.toGasStation()));
          _invalidateAllFilteredStationsCache();
          loadedFromCache = true;
        }

        // We mark these provinces as loaded to prevent network calls since Isar had them
        for (var e in cachedEntities) {
          final pCode = _provinceLookupService.getProvinceCodeFromCoordinates(
            e.latitude,
            e.longitude,
          );
          if (pCode != null) _loadedProvinceCodes.add(pCode);
        }
      }

      if (loadedFromCache) {
        notifyListeners();
      }

      // Re-evaluate what's missing after Isar cache check
      final stillMissingProvinces = visibleProvinces
          .where((code) => !_loadedProvinceCodes.contains(code))
          .toList();

      if (stillMissingProvinces.isNotEmpty) {
        final allProvinces = await _apiService.fetchProvinces();
        await _fetchAndSaveProvincesBatch(stillMissingProvinces, allProvinces);
      }

      for (final c in missingCountries) {
        final adapter = _adapters[c];
        if (adapter != null) {
          // Fire-and-forget for countries so we don't block
          _fetchBulkStations(adapter: adapter).catchError((e) {
            debugPrint('Dynamic map load error for ${c.code}: $e');
          });
        }
      }
    } catch (e, stack) {
      _logError('Error checking and loading map data in background', e, stack);
    } finally {
      _isBackgroundLoading = false;
    }
  }

  /// Calculate price thresholds per country for loaded stations and fuel type
  /// This is O(N) but only runs once when data/filter changes, not per item
  void updateLowHighThresholds() {
    _lowPriceThresholdsByCountry.clear();
    _highPriceThresholdsByCountry.clear();
    _minPriceByCountry.clear();
    _maxPriceByCountry.clear();

    final stationsToProcess = _stations.isNotEmpty ? _stations : _listStations;
    if (stationsToProcess.isEmpty) return;

    final Map<Country, List<double>> pricesByCountry = {};
    for (final s in stationsToProcess) {
      if (!s.hasPrice(_selectedFuelType)) continue;
      final price =
          _cachedDiscountedPrices[s.id] ?? s.getPrice(_selectedFuelType);
      if (price != null) {
        pricesByCountry.putIfAbsent(s.country, () => []).add(price);
      }
    }

    for (final entry in pricesByCountry.entries) {
      final country = entry.key;
      final prices = entry.value;
      if (prices.isEmpty) continue;
      prices.sort();
      _minPriceByCountry[country] = prices.first;
      _maxPriceByCountry[country] = prices.last;
      _lowPriceThresholdsByCountry[country] =
          prices[(prices.length * 0.33).floor()];
      _highPriceThresholdsByCountry[country] =
          prices[(prices.length * 0.66).floor()];
    }
  }

  /// Get price category using pre-calculated per-country thresholds (O(1))
  PriceCategory getCategoryForPrice(double? price, [Country? country]) {
    if (price == null) return PriceCategory.unknown;
    final targetCountry = country ?? _selectedCountry;
    final low = _lowPriceThresholdsByCountry[targetCountry];
    final high = _highPriceThresholdsByCountry[targetCountry];

    if (low == null || high == null) {
      return PriceCategory.medium;
    }

    if (price <= low) return PriceCategory.low;
    if (price >= high) return PriceCategory.high;
    return PriceCategory.medium;
  }

  /// Get price category for a specific station (supports province-based excellent rank)
  PriceCategory getCategoryForStation(GasStation station) {
    if (!station.hasPrice(_selectedFuelType)) return PriceCategory.unknown;

    if (_excellentStationIds.contains(station.id)) {
      return PriceCategory.excellent;
    }

    return getCategoryForPrice(
      getDiscountedPrice(station, _selectedFuelType),
      station.country,
    );
  }

  /// Position (0..1) of the station's discounted price within its country's
  /// price range, for shading price tags on a gradient from the cheapest (0)
  /// to the most expensive (1). Null when the station has no price or the
  /// range has not been computed yet. The position is eased logarithmically
  /// so the gradient advances quickly among the cheaper stations (the first
  /// elements of a price-sorted list) and compresses at the expensive end,
  /// which users rarely scroll to.
  double? getPriceGradientPosition(GasStation station) {
    final price =
        _cachedDiscountedPrices[station.id] ??
        station.getPrice(_selectedFuelType);
    if (price == null) return null;
    final min = _minPriceByCountry[station.country];
    final max = _maxPriceByCountry[station.country];
    if (min == null || max == null) return null;
    if ((max - min).abs() < 0.0001) return 0.5;
    final position = ((price - min) / (max - min)).clamp(0.0, 1.0);
    // Logarithmic easing, strongly front-loaded: small price differences
    // among the cheaper stations cover most of the gradient.
    const logScale = 100;
    return (log(1 + logScale * position) / log(1 + logScale)).toDouble();
  }

  /// Get the discounted price for a station and fuel type.
  /// Uses cached values for the current selected fuel type for performance.
  double? getDiscountedPrice(GasStation station, FuelType fuelType) {
    final originalPrice = station.getPrice(fuelType);
    if (originalPrice == null) return null;

    if (fuelType == _selectedFuelType) {
      return _cachedDiscountedPrices[station.id] ?? originalPrice;
    }

    // Calculate on the fly for non-selected fuel types (e.g. in detail screen)
    return DiscountApplier.applyDiscounts(
      station,
      originalPrice,
      _userDiscounts,
    );
  }

  /// Check if a station has any active discount for the given fuel type.
  bool isDiscounted(GasStation station, FuelType fuelType) {
    final original = station.getPrice(fuelType);
    if (original == null) return false;
    final discounted = getDiscountedPrice(station, fuelType);
    return discounted != null && discounted < (original - 0.0001);
  }
}

enum PriceCategory { excellent, low, medium, high, unknown }
