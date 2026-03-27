import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'preferences_service.dart';
import '../widgets/review_dialog.dart';

class ReviewService {
  static const int _minLaunchCount = 5;
  static const int _daysUntilNextPrompt = 7;

  final PreferencesService _prefsService;
  final InAppReview _inAppReview = InAppReview.instance;

  ReviewService(this._prefsService);

  /// Called on app startup to handle launch counting and potentially showing the review dialog.
  Future<void> handleAppStartup(BuildContext context) async {
    await _prefsService.incrementAppLaunchCount();

    if (_shouldShowReviewDialog()) {
      if (context.mounted) {
        _showReviewDialog(context);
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

  void _showReviewDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => ReviewDialog(
        onPositiveResponse: () async {
          // They like the app, ask for native review
          // Mark as declined forever so we don't ask again
          await _prefsService.setReviewDeclinedForever();
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }

          if (await _inAppReview.isAvailable()) {
            await _inAppReview.requestReview();
          } else {
            await _inAppReview.openStoreListing(
              appStoreId: 'com.oriolgds.gasofa',
            );
          }
        },
        onNegativeResponse: () {
          // They don't like it, we will show suggestions form in the widget.
          // Don't ask again.
          _prefsService.setReviewDeclinedForever();
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
        },
        onLater: () {
          _prefsService.setReviewLaterDate(DateTime.now());
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
        },
        onNever: () {
          _prefsService.setReviewDeclinedForever();
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop();
          }
        },
      ),
    );
  }
}
