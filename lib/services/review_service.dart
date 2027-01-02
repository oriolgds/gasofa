import 'package:material_ui/material_ui.dart';
import 'package:in_app_review/in_app_review.dart';

import '../config/build_config.dart';
import 'preferences_service.dart';

class ReviewService {
  static const int _minLaunchCount = 5;
  static const int _daysUntilNextPrompt = 7;

  final PreferencesService _prefsService;
  final InAppReview _inAppReview = InAppReview.instance;

  ReviewService(this._prefsService);

  /// Called on app startup to handle launch counting and potentially showing the review dialog.
  Future<void> handleAppStartup(BuildContext context) async {
    if (isFdroidBuild) return;

    await _prefsService.incrementAppLaunchCount();

    if (_shouldShowReviewDialog()) {
      await _prefsService.setReviewDeclinedForever();
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
      } else {
        await _inAppReview.openStoreListing(appStoreId: 'com.oriolgds.gasofa');
      }
    }
  }

  bool _shouldShowReviewDialog() {
    // 1. Check if user already declined forever or reviewed
    if (_prefsService.reviewDeclinedForever) {
      return false;
    }

    // 2. Check minimum launch count
    if (_prefsService.appLaunchCount < _minLaunchCount) {
      return false;
    }

    // 3. Check "Ask Later" date
    final laterDate = _prefsService.reviewLaterDate;
    if (laterDate != null) {
      final now = DateTime.now();
      final difference = now.difference(laterDate).inDays;
      if (difference < _daysUntilNextPrompt) {
        return false;
      }
    }

    return true;
  }
}
