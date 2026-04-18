import 'package:flutter/foundation.dart';
import '../models/user_discount.dart';
import '../services/database_service.dart';

class UserDiscountsProvider with ChangeNotifier {
  List<UserDiscount> _discounts = [];
  bool _isLoading = false;

  List<UserDiscount> get discounts => _discounts;
  bool get isLoading => _isLoading;

  UserDiscountsProvider() {
    _loadDiscounts();
  }

  Future<void> _loadDiscounts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final dbService = DatabaseService();
      _discounts = await dbService.getUserDiscounts();
    } catch (e) {
      debugPrint('Error loading user discounts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDiscount(UserDiscount discount) async {
    _discounts.add(discount);
    await _saveDiscounts();
  }

  Future<void> updateDiscount(int id, UserDiscount newDiscount) async {
    final index = _discounts.indexWhere((d) => d.id == id);
    if (index != -1) {
      // Keep original ID
      final originalId = _discounts[index].id;
      newDiscount.id = originalId;
      _discounts[index] = newDiscount;
      await _saveDiscounts();
    }
  }

  Future<void> removeDiscount(int id) async {
    _discounts.removeWhere((d) => d.id == id);
    await _saveDiscounts();
  }

  Future<void> _saveDiscounts() async {
    try {
      final dbService = DatabaseService();
      await dbService.saveUserDiscounts(_discounts);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving user discounts: \$e');
    }
  }
}
