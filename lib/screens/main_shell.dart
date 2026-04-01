/// Main shell with bottom navigation bar
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/gas_stations_provider.dart';
import '../widgets/fuel_picker_sheet.dart';
import 'list_screen.dart';
import 'map_screen.dart';
import 'favorites_screen.dart';
import 'more_menu_screen.dart';
import '../services/update_service.dart';
import '../services/preferences_service.dart';
import '../services/review_service.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _navIndex = 0;
  bool _hideBottomNav = false;

  // Tutorial Keys
  final GlobalKey _filtersKey = GlobalKey();
  final GlobalKey _moreNavKey = GlobalKey();
  final GlobalKey _fuelNavKey = GlobalKey();
  TutorialCoachMark? _tutorialCoachMark;
  bool _isTutorialShowing = false;

  int get _pageIndex {
    if (_navIndex == 0) return 0;
    if (_navIndex == 1) return 1;
    if (_navIndex == 3) return 2;
    if (_navIndex == 4) return 3;
    return 0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<GasStationsProvider>();
    await provider.fetchUserLocation();
    await provider.fetchStations();

    // Check for updates at startup
    if (mounted) {
      context.read<UpdateService>().checkForUpdate();
    }

    // Check if we should show the review dialog
    if (mounted) {
      final prefs = await PreferencesService.getInstance();
      final reviewService = ReviewService(prefs);
      // Ensure we have a context to show the dialog
      if (mounted) {
        await reviewService.handleAppStartup(context);
      }

      // Check for tutorial
      if (mounted) {
        if (!prefs.hasSeenMainTutorial) {
          _checkAndShowTutorial();
        }
      }
    }
  }

  void _checkAndShowTutorial() {
    if (_isTutorialShowing || !mounted) return;

    // Check if the provider is still loading stations.
    // We want to wait until it's done so the filters button is visible.
    final provider = context.read<GasStationsProvider>();
    if (provider.loadingState == LoadingState.loading ||
        provider.loadingState == LoadingState.syncing) {
      // Re-evaluate when the provider updates
      provider.addListener(_onProviderUpdateForTutorial);
      return;
    }

    _showTutorial();
  }

  void _onProviderUpdateForTutorial() {
    if (!mounted) return;
    final provider = context.read<GasStationsProvider>();
    if (provider.loadingState != LoadingState.loading &&
        provider.loadingState != LoadingState.syncing) {
      provider.removeListener(_onProviderUpdateForTutorial);
      _showTutorial();
    }
  }

  void _showTutorial() {
    if (_isTutorialShowing || !mounted) return;
    _isTutorialShowing = true;

    // Ensure PreferencesService is updated so we don't show it again
    PreferencesService.getInstance().then((prefs) {
      prefs.setHasSeenMainTutorial();
    });

    // Slight delay to ensure widgets are built and laid out after loading state changes
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _createTutorial();
      _tutorialCoachMark?.show(context: context);
    });
  }

  void _createTutorial() {
    _tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(),
      colorShadow: Colors.black,
      textSkip: "tutorial_skip".tr(),
      paddingFocus: 10,
      opacityShadow: 0.8,
      onSkip: () {
        PreferencesService.getInstance().then((prefs) => prefs.skipAllTutorials());
        return true;
      },
      onFinish: () {
        // Auto-navigate to More screen after finishing the tutorial on MainShell
        _onNavTap(4);
      },
      onClickTarget: (target) {
        if (target.keyTarget == _moreNavKey) {
           _onNavTap(4);
        }
      },
      onClickOverlay: (target) {
        if (target.keyTarget == _moreNavKey) {
           _onNavTap(4);
        }
      },
    );
  }

  List<TargetFocus> _createTargets() {
    List<TargetFocus> targets = [];

    // Check if the filters button is visible (it might not be if list is empty,
    // but usually on first launch it's visible soon after load)
    if (_filtersKey.currentContext != null) {
      targets.add(
        TargetFocus(
          identify: "filters_target",
          keyTarget: _filtersKey,
          alignSkip: Alignment.topRight,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              builder: (context, controller) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "tutorial_filters".tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20.0,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    }

    targets.add(
      TargetFocus(
        identify: "fuel_nav_target",
        keyTarget: _fuelNavKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "tutorial_fuel".tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );

    targets.add(
      TargetFocus(
        identify: "more_nav_target",
        keyTarget: _moreNavKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.top,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "tutorial_more_tab".tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );

    return targets;
  }

  void _onNavTap(int index) {
    if (index == 2) {
      final provider = context.read<GasStationsProvider>();
      showFuelPickerSheet(context, provider);
      return;
    }
    setState(() => _navIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          IndexedStack(
            index: _pageIndex,
            children: [
              ListScreenRedesigned(filtersKey: _filtersKey),
              FavoritesScreen(isActive: _pageIndex == 1),
              MapScreenRedesigned(
                onStationSelected: (isSelected) {
                  if (mounted && _hideBottomNav != isSelected) {
                    setState(() => _hideBottomNav = isSelected);
                  }
                },
              ),
              MoreMenuScreen(isActive: _pageIndex == 3),
            ],
          ),
          // Persistent Top Bar / Header
          if (_navIndex != 4) _buildPersistentTopBar(context),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            left: 0,
            right: 0,
            bottom: _hideBottomNav ? -120 : 0,
            child: _buildFloatingBottomNav(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPersistentTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    final isFixed = _navIndex == 0 || _navIndex == 1;

    if (!isFixed) {
      // Keep it floating for Map screen to maximize view
      return Positioned(
        top: topPadding + 8,
        left: 20,
        child: _buildTopFuelSelector(context),
      );
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: EdgeInsets.only(
              top: topPadding,
              left: 20,
              right: 20,
              bottom: 12,
            ),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor.withAlpha(200),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withAlpha(60),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTopFuelSelector(context),
                    // Sync/Status info in the top bar
                    _buildTopStatusInfo(context),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopStatusInfo(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        final stations = _navIndex == 0
            ? provider.filteredStations
            : provider.favoriteStations;

        final isLoading =
            (provider.loadingState == LoadingState.loading ||
                provider.loadingState == LoadingState.syncing ||
                provider.processingStatus != null) &&
            stations.isEmpty;

        if (isLoading) {
          // Subtle skeleton when completely uninitialized
          return Container(
            width: 80,
            height: 16,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withAlpha(150),
              borderRadius: BorderRadius.circular(8),
            ),
          );
        }

        return Text(
          'gas_stations_count'.tr(args: [stations.length.toString()]),
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }

  Widget _buildTopFuelSelector(BuildContext context) {
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        final selectorColor = provider.selectedFuelType.color;
        return GestureDetector(
          onTap: () => showFuelPickerSheet(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withAlpha(235),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: selectorColor.withAlpha(40), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  provider.selectedFuelType.icon,
                  size: 16,
                  color: selectorColor,
                ),
                const SizedBox(width: 8),
                Text(
                  provider.selectedFuelType.localizedName,
                  style: TextStyle(
                    color: selectorColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: selectorColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingBottomNav(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha(240),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(
                      theme.brightness == Brightness.dark ? 60 : 20,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withAlpha(50),
                  width: 1,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _NavItem(
                        icon: Icons.format_list_bulleted_rounded,
                        label: 'list'.tr(),
                        selected: _navIndex == 0,
                        onTap: () => _onNavTap(0),
                      ),
                      _NavItem(
                        icon: Icons.favorite_rounded,
                        label: 'favorites'.tr(),
                        selected: _navIndex == 1,
                        onTap: () => _onNavTap(1),
                      ),
                      // Spacer for the center button
                      const Expanded(child: SizedBox()),
                      _NavItem(
                        icon: Icons.map_outlined,
                        label: 'map'.tr(),
                        selected: _navIndex == 3,
                        onTap: () => _onNavTap(3),
                      ),
                      Consumer<UpdateService>(
                        builder: (context, updateService, _) {
                          return _NavItem(
                            key: _moreNavKey,
                            icon: Icons.menu_rounded,
                            label: 'more'.tr(),
                            selected: _navIndex == 4,
                            hasBadge: updateService.updateAvailable,
                            onTap: () => _onNavTap(4),
                          );
                        },
                      ),
                    ],
                  ),
                  // The highlighted floating Fuel Selector exactly in the middle
                  Positioned(
                    top: -12, // Protrudes upwards
                    child: _FuelNavItem(
                      key: _fuelNavKey,
                      iconColor: provider.selectedFuelType.color,
                      onTap: () => _onNavTap(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Standard nav item ──────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool hasBadge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    this.hasBadge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.all(selected ? 10 : 6),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withAlpha(40)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Badge(
                  isLabelVisible: hasBadge,
                  backgroundColor: Colors.redAccent,
                  smallSize: 8,
                  child: Icon(icon, size: 24, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Fuel selector nav item (centre) ────────────────────────────────────────

class _FuelNavItem extends StatelessWidget {
  final Color iconColor;
  final VoidCallback onTap;

  const _FuelNavItem({required this.iconColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: iconColor.withAlpha(60),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: iconColor.withAlpha(50), width: 2),
        ),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: iconColor.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.local_gas_station_rounded,
            size: 28,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
