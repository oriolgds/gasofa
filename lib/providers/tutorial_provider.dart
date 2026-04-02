/// Tutorial state management
library;

import 'package:flutter/material.dart';
import '../services/preferences_service.dart';

/// All tutorial steps in linear order.
/// Steps 0-5: MainShell bottom nav walkthrough
/// Step 6: MainShell - tap a station card
/// Step 7: StationDetailScreen - price history
/// Step 8: MainShell/MoreMenu - tap EU stats  
/// Step 9: EuStatsScreen - explain EU stats page
enum TutorialStep {
  listNav,         // 0
  favoritesNav,    // 1
  fuelSelector,    // 2
  mapNav,          // 3
  mapControls,     // 4
  moreNav,         // 5
  tapStation,      // 6
  priceHistory,    // 7
  euStatsTap,      // 8
  euStatsPage,     // 9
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
  Future<void> completeTutorial() async {
    _isActive = false;
    notifyListeners();
    final prefs = await PreferencesService.getInstance();
    await prefs.completeTutorial();
  }

  /// Skip the tutorial (same as complete but called from skip button).
  Future<void> skipTutorial() async {
    await completeTutorial();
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
