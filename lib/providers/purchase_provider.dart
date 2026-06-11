import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class PurchaseProvider extends ChangeNotifier {
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _purchaseSuccess = false;
  bool get purchaseSuccess => _purchaseSuccess;

  static const Set<String> _kProductIds = <String>{
    'coffee_1',
    'soda_2',
    'menu_5',
  };

  PurchaseProvider() {
    final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
    _subscription = purchaseUpdated.listen(
      _onPurchaseUpdated,
      onError: (error) {
        _errorMessage = error.toString();
        _loading = false;
        notifyListeners();
      },
    );
    _initialize();
  }

  // Reloads connection and queries products
  Future<void> reload() async {
    await _initialize();
  }

  void resetPurchaseSuccess() {
    _purchaseSuccess = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _initialize() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _isAvailable = await _iap.isAvailable();
      if (_isAvailable) {
        final ProductDetailsResponse response = await _iap.queryProductDetails(
          _kProductIds,
        );
        if (response.notFoundIDs.isNotEmpty) {
          debugPrint(
            'GASOFA: In-app purchase products not found: ${response.notFoundIDs}',
          );
        }
        _products = response.productDetails;
        // Sort products by price ascending
        _products.sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
      } else {
        debugPrint('GASOFA: Play Store billing client is not available.');
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('GASOFA: Error initializing billing: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> buyDonation(ProductDetails productDetails) async {
    _loading = true;
    _errorMessage = null;
    _purchaseSuccess = false;
    notifyListeners();

    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: productDetails,
      );
      // Donations are consumable so they can be bought multiple times
      await _iap.buyConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      _errorMessage = e.toString();
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _onPurchaseUpdated(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    final List<Future<void>> completePurchaseFutures = [];

    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _loading = true;
        notifyListeners();
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          _errorMessage = purchaseDetails.error?.message ?? 'Purchase failed';
          _loading = false;
          notifyListeners();
        } else if (purchaseDetails.status == PurchaseStatus.canceled) {
          _loading = false;
          notifyListeners();
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          _purchaseSuccess = true;
          _loading = false;
          notifyListeners();
        }

        if (purchaseDetails.pendingCompletePurchase) {
          completePurchaseFutures.add(() async {
            try {
              await _iap.completePurchase(purchaseDetails);
            } catch (e) {
              debugPrint('GASOFA: Error completing purchase: $e');
            }
          }());
        }
      }
    }

    if (completePurchaseFutures.isNotEmpty) {
      await Future.wait(completePurchaseFutures);
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
