import 'dart:math';

import 'package:flutter/foundation.dart';
import '../config/constants.dart';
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
      if (_ensureColorIndexes()) {
        // Persist once here instead of letting cards update the provider
        // while building.
        await dbService.saveUserDiscounts(_discounts);
      }
    } catch (e) {
      debugPrint('Error loading user discounts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDiscount(UserDiscount discount) async {
    _discounts.add(discount);
    _ensureColorIndexes();
    await _saveDiscounts();
  }

  /// Restores a deleted discount at its previous position when possible.
  Future<void> restoreDiscount(UserDiscount discount, int index) async {
    if (_discounts.any((d) => d.id == discount.id)) return;
    var insertIndex = index >= 0 ? index : _discounts.length;
    if (insertIndex > _discounts.length) {
      insertIndex = _discounts.length;
    }
    _discounts.insert(insertIndex, discount);
    _ensureColorIndexes();
    await _saveDiscounts();
  }

  /// Assigns a wallet gradient to discounts missing one, so widgets never
  /// need to trigger provider updates while building.
  bool _ensureColorIndexes() {
    var changed = false;
    final random = Random();
    for (final discount in _discounts) {
      final index = discount.colorIndex;
      if (index == null ||
          index < 0 ||
          index >= AppColors.walletGradients.length) {
        discount.colorIndex = random.nextInt(AppColors.walletGradients.length);
        changed = true;
      }
    }
    return changed;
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
