/// Tutorial state management
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/preferences_service.dart';
import '../services/analytics_service.dart';

/// All tutorial steps in linear order.
/// Steps 0-4: MainShell bottom nav walkthrough (informational, no forced navigation)
/// Step 5: Force tap on a station card → navigate to detail
/// Step 6: StationDetailScreen – explain price history
enum TutorialStep {
  listNav,      // 0 – informational
  favoritesNav, // 1 – informational
  fuelSelector, // 2 – informational
  mapNav,       // 3 – informational
  moreNav,      // 4 – informational
  tapStation,   // 5 – force tap
  priceHistory, // 6 – informational (on detail screen)
}

class TutorialProvider extends ChangeNotifier {
  bool _isActive = false;
  TutorialStep _currentStep = TutorialStep.listNav;

  bool get isActive => _isActive;
  TutorialStep get currentStep => _currentStep;
  int get currentStepIndex => _currentStep.index;
  int get totalSteps => TutorialStep.values.length;

  /// Start the tutorial from the beginning.
  void startTutorial() {
    _isActive = true;
    _currentStep = TutorialStep.listNav;
    notifyListeners();

    // Mark as completed immediately so it doesn't show again on next launch
    // even if the user never finishes or skips it manually.
    PreferencesService.getInstance().then((prefs) {
      prefs.completeTutorial();
    });
  }

  /// Advance to the next step. If we're at the last step, complete the tutorial.
  void nextStep() {
    final nextIndex = _currentStep.index + 1;
    if (nextIndex >= TutorialStep.values.length) {
      completeTutorial();
    } else {
      _currentStep = TutorialStep.values[nextIndex];
      notifyListeners();
    }
  }

  /// Jump to a specific step (used for phase transitions).
  void goToStep(TutorialStep step) {
    _currentStep = step;
    notifyListeners();
  }

  /// Skip or complete the tutorial.
  Future<void> completeTutorial({bool skipped = false}) async {
    _isActive = false;
    notifyListeners();
    final prefs = await PreferencesService.getInstance();
    await prefs.completeTutorial();

    try {
      if (skipped) {
        await AnalyticsService.logEvent('tutorial_skipped');
      } else {
        await AnalyticsService.logEvent('tutorial_completed');
      }
    } catch (e) {
      debugPrint('Error logging tutorial analytics: $e');
    }
  }

  /// Skip the tutorial (same as complete but called from skip button).
  Future<void> skipTutorial() async {
    await completeTutorial(skipped: true);
  }

  /// Check if we should show the tutorial on app launch.
  Future<bool> shouldShowTutorial() async {
    final prefs = await PreferencesService.getInstance();
    return !prefs.isTutorialCompleted;
  }

  /// Reset for replay.
  Future<void> resetTutorial() async {
    final prefs = await PreferencesService.getInstance();
    await prefs.resetTutorial();
  }
}
