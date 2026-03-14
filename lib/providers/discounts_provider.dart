import 'package:flutter/material.dart';
import '../models/discount_plan.dart';
import '../services/api_service.dart';
import '../providers/gas_stations_provider.dart'; // For LoadingState enum

class DiscountsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<DiscountPlan> _plans = [];
  LoadingState _loadingState = LoadingState.idle;
  String? _errorMessage;

  List<DiscountPlan> get plans => _plans;
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDiscounts() async {
    if (_loadingState == LoadingState.loading) return;

    _loadingState = LoadingState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _plans = await _apiService.fetchDiscountPlans();
      _loadingState = LoadingState.loaded;
    } catch (e) {
      _loadingState = LoadingState.error;
      _errorMessage = 'Error al cargar los planes de descuento. Por favor, inténtalo de nuevo.';
      debugPrint('Error fetching discounts: $e');
    } finally {
      notifyListeners();
    }
  }
}
