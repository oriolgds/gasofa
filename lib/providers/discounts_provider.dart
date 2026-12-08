import 'package:material_ui/material_ui.dart';
import '../models/discount_plan.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../providers/gas_stations_provider.dart'; // For LoadingState enum

class DiscountsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<DiscountPlan> _plans = [];
  LoadingState _loadingState = LoadingState.idle;
  String? _errorMessage;

  List<DiscountPlan> get plans => _plans;
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDiscounts({bool forceRefresh = false}) async {
    if (_loadingState == LoadingState.loading) return;

    _loadingState = LoadingState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final dbService = DatabaseService();

      // Try to load from cache first if not explicitly refreshing
      if (!forceRefresh) {
        final cachedPlans = await dbService.getDiscountPlans();
        if (cachedPlans.isNotEmpty) {
          _plans = cachedPlans;
          _loadingState = LoadingState.loaded;
          notifyListeners();
          return;
        }
      }

      _plans = await _apiService.fetchDiscountPlans();
      await dbService.saveDiscountPlans(_plans);
      _loadingState = LoadingState.loaded;
    } catch (e) {
      final dbService = DatabaseService();
      final cachedPlans = await dbService.getDiscountPlans();
      if (cachedPlans.isNotEmpty) {
        _plans = cachedPlans;
        _loadingState = LoadingState.loaded;
        // Optionally notify about using old data, but usually just show the data
      } else {
        _loadingState = LoadingState.error;
        _errorMessage =
            'Error al cargar los planes de descuento. Por favor, inténtalo de nuevo.';
      }
      debugPrint('Error fetching discounts: $e');
    } finally {
      notifyListeners();
    }
  }
}
