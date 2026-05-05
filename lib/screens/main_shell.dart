/// Main shell with bottom navigation bar and tutorial orchestration
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/tutorial_provider.dart';
import '../widgets/fuel_picker_sheet.dart';
import '../widgets/tutorial_overlay.dart';
import 'list_screen.dart';
import 'map_screen.dart';
import 'favorites_screen.dart';
import 'more_menu_screen.dart';
import '../services/update_service.dart';
import '../services/preferences_service.dart';
import '../services/review_service.dart';
import 'station_detail_screen.dart';
import 'package:flutter/cupertino.dart';
import '../providers/announcements_provider.dart';
import 'announcements_screen.dart';
import '../widgets/announcement_modal.dart';
import '../widgets/announcement_overlay.dart';
import '../models/announcement.dart';
import 'discounts_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _navIndex = 0;
  bool _hideBottomNav = false;

  // ── Tutorial GlobalKeys ────────────────────────────────────────────────────
  final GlobalKey _listNavKey = GlobalKey(debugLabel: 'listNav');
  final GlobalKey _favoritesNavKey = GlobalKey(debugLabel: 'favoritesNav');
  final GlobalKey _fuelSelectorNavKey = GlobalKey(debugLabel: 'fuelSelectorNav');
  final GlobalKey _mapNavKey = GlobalKey(debugLabel: 'mapNav');
  final GlobalKey _moreNavKey = GlobalKey(debugLabel: 'moreNav');
  final GlobalKey _mapControlsKey = GlobalKey(debugLabel: 'mapControls');
  final GlobalKey _firstStationCardKey =
      GlobalKey(debugLabel: 'firstStationCard');
  final ScrollController _listScrollController = ScrollController();
  late PageController _pageController;

  int get _pageIndex {
    if (_navIndex == 0) return 0;
    if (_navIndex == 1) return 1;
    if (_navIndex == 3) return 2;
    if (_navIndex == 4) return 3;
    return 0;
  }

  OverlayEntry? _announcementOverlay;

  @override
  void initState() {
    super.initState();
    // Add listener to handle tutorial starts/restarts
    context.read<TutorialProvider>().addListener(_onTutorialChanged);
    context.read<AnnouncementsProvider>().addListener(_onAnnouncementsChanged);
    
    _pageController = PageController(initialPage: _pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadInitialData();
    });
  }

  void _onAnnouncementsChanged() async {
    if (!mounted) return;
    final provider = context.read<AnnouncementsProvider>();
    if (provider.isLoading) return;

    final prefs = await PreferencesService.getInstance();
    if (!mounted) return;
    if (prefs.isFirstSession) return;

    // Show modal if any
    final modal = provider.getNewestUnseenModal();
    if (modal != null) {
      AnnouncementModal.show(context, modal);
    }

    // Show overlay if any and not already showing
    final overlay = provider.getNewestUnseenOverlay();
    if (overlay != null && _announcementOverlay == null) {
      _showAnnouncementOverlay(overlay);
    }
  }

  void _showAnnouncementOverlay(Announcement announcement) {
    _announcementOverlay = OverlayEntry(
      builder: (context) => AnnouncementOverlay(
        announcement: announcement,
        onDismissed: () {
          _announcementOverlay?.remove();
          _announcementOverlay = null;
        },
      ),
    );
    Overlay.of(context).insert(_announcementOverlay!);
    context.read<AnnouncementsProvider>().markAsSeen(announcement.id);
  }

  @override
  void dispose() {
    // Provider might been already disposed during shutdown
    try {
      context.read<TutorialProvider>().removeListener(_onTutorialChanged);
      context.read<AnnouncementsProvider>().removeListener(_onAnnouncementsChanged);
    } catch (_) {}
    _announcementOverlay?.remove();
    _listScrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTutorialChanged() {
    if (!mounted) return;
    final tutorial = context.read<TutorialProvider>();
    // Whenever tutorial starts (active at the first step), jump to list tab
    // and scroll to the top so the first station card is visible for tapping.
    if (tutorial.isActive && tutorial.currentStepIndex == 0) {
      if (_navIndex != 0) {
        setState(() => _navIndex = 0);
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      }

      // Reset filters so we are guaranteed to see some stations to tap
      final provider = context.read<GasStationsProvider>();
      provider.clearAllFilters();
      provider.clearCityFilter();

      if (_listScrollController.hasClients) {
        _listScrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } else if (tutorial.isActive && tutorial.currentStep == TutorialStep.tapStation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_listScrollController.hasClients) return;
        final ctx = _firstStationCardKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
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
      if (mounted) {
        await reviewService.handleAppStartup(context);
      }
    }

    // Start tutorial if not completed (triggered right after onboarding/first data load)
    if (mounted) {
      final tutorialProvider = context.read<TutorialProvider>();
      final shouldShow = await tutorialProvider.shouldShowTutorial();
      if (shouldShow && mounted) {
        // Small delay after data load for a smooth experience
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          tutorialProvider.startTutorial();
        }
      }
    }
  }

  void _onNavTap(int index) {
    if (index == 2) {
      final provider = context.read<GasStationsProvider>();
      showFuelPickerSheet(context, provider);
      return;
    }

    if (index == 0 && _navIndex == 0) {
      if (_listScrollController.hasClients) {
        _listScrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    }

    setState(() => _navIndex = index);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(_pageIndex);
    }
  }

  // ── Tutorial step handler ──────────────────────────────────────────────────

  void _handleTutorialTargetTap(TutorialProvider tutorial) {
    // Only tapStation requires a forced tap — navigate to the detail screen
    if (tutorial.currentStep == TutorialStep.tapStation) {
      final provider = context.read<GasStationsProvider>();
      if (provider.filteredStations.isNotEmpty) {
        tutorial.nextStep();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StationDetailScreen(
              station: provider.filteredStations.first,
              showTutorial: true,
            ),
          ),
        );
      }
    }
    // All other steps are informational — their Next button calls tutorial.nextStep() directly
  }

  // ── Tutorial step config for current step ─────────────────────────────────

  TutorialStepConfig? _getTutorialConfig(TutorialStep step) {
    switch (step) {
      // All nav steps: informational only — Next button, no forced navigation
      case TutorialStep.listNav:
        return TutorialStepConfig(
          targetKey: _listNavKey,
          titleKey: 'tutorial_step_list_title',
          descriptionKey: 'tutorial_step_list_desc',
          shape: SpotlightShape.circle,
          padding: 12,
          tooltipAlign: TooltipAlign.above,
          requireTapOnTarget: false,
        );

      case TutorialStep.favoritesNav:
        return TutorialStepConfig(
          targetKey: _favoritesNavKey,
          titleKey: 'tutorial_step_favorites_title',
          descriptionKey: 'tutorial_step_favorites_desc',
          shape: SpotlightShape.circle,
          padding: 12,
          tooltipAlign: TooltipAlign.above,
          requireTapOnTarget: false,
        );

      case TutorialStep.fuelSelector:
        return TutorialStepConfig(
          targetKey: _fuelSelectorNavKey,
          titleKey: 'tutorial_step_fuel_selector_title',
          descriptionKey: 'tutorial_step_fuel_selector_desc',
          shape: SpotlightShape.circle,
          padding: 12,
          tooltipAlign: TooltipAlign.above,
          requireTapOnTarget: false,
        );

      case TutorialStep.mapNav:
        return TutorialStepConfig(
          targetKey: _mapNavKey,
          titleKey: 'tutorial_step_map_title',
          descriptionKey: 'tutorial_step_map_desc',
          shape: SpotlightShape.circle,
          padding: 12,
          tooltipAlign: TooltipAlign.above,
          requireTapOnTarget: false,
        );

      case TutorialStep.moreNav:
        return TutorialStepConfig(
          targetKey: _moreNavKey,
          titleKey: 'tutorial_step_more_title',
          descriptionKey: 'tutorial_step_more_desc',
          shape: SpotlightShape.circle,
          padding: 12,
          tooltipAlign: TooltipAlign.above,
          requireTapOnTarget: false,
        );

      // tapStation: force user to tap a card to continue
      case TutorialStep.tapStation:
        return TutorialStepConfig(
          targetKey: _firstStationCardKey,
          titleKey: 'tutorial_step_tap_station_title',
          descriptionKey: 'tutorial_step_tap_station_desc',
          shape: SpotlightShape.roundedRect,
          padding: 8,
          tooltipAlign: TooltipAlign.below,
        );

      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TutorialProvider>(
      builder: (context, tutorial, _) {
        final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

        final contentStack = Stack(
          children: [
              PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  int newNavIndex = index;
                  if (index == 2) newNavIndex = 3;
                  if (index == 3) newNavIndex = 4;
                  if (_navIndex != newNavIndex) {
                    setState(() => _navIndex = newNavIndex);
                  }
                },
                children: [
                  _KeepAlivePage(
                    child: ListScreenRedesigned(
                      firstStationCardKey: _firstStationCardKey,
                      scrollController: _listScrollController,
                    ),
                  ),
                  _KeepAlivePage(
                    child: FavoritesScreen(isActive: _pageIndex == 1),
                  ),
                  _KeepAlivePage(
                    child: MapScreenRedesigned(
                      mapControlsKey: _mapControlsKey,
                      onStationSelected: (isSelected) {
                        if (mounted && _hideBottomNav != isSelected) {
                          setState(() => _hideBottomNav = isSelected);
                        }
                      },
                    ),
                  ),
                  const _KeepAlivePage(
                    child: MoreMenuScreen(),
                  ),
                ],
              ),
              // Persistent Top Bar / Header
              if (_navIndex != 4) _buildPersistentTopBar(context),

              if (!isLandscape)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  left: 0,
                  right: 0,
                  bottom: _hideBottomNav ? -120 : 0,
                  child: _buildFloatingBottomNav(context),
                ),

              // ── Tutorial Overlay ────────────────────────────────────────
              if (tutorial.isActive) ...[
                () {
                  final config = _getTutorialConfig(tutorial.currentStep);
                  if (config != null) {
                    return TutorialOverlayWidget(
                      key: ValueKey(tutorial.currentStep),
                      config: config,
                      stepIndex: tutorial.currentStepIndex,
                      totalSteps: tutorial.totalSteps,
                      onNext: () => tutorial.nextStep(),
                      onSkip: () => tutorial.skipTutorial(),
                      onTargetTapped: () =>
                          _handleTutorialTargetTap(tutorial),
                    );
                  }
                  return const SizedBox.shrink();
                }(),
              ],
            ],
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: isLandscape
              ? Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _hideBottomNav ? 0 : 104,
                      curve: Curves.easeOutCubic,
                      child: ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.centerLeft,
                          maxWidth: 104,
                          child: _buildSideNav(context),
                        ),
                      ),
                    ),
                    Expanded(child: contentStack),
                  ],
                )
              : contentStack,
        );
      },
    );
  }

  Widget _buildSideNav(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        return SafeArea(
          right: false,
          child: Container(
            width: 104,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(
                    theme.brightness == Brightness.dark ? 60 : 20,
                  ),
                  blurRadius: 10,
                  offset: const Offset(4, 0),
                ),
              ],
              border: Border(
                right: BorderSide(
                  color: theme.colorScheme.outlineVariant.withAlpha(50),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SideNavItem(
                  key: _listNavKey,
                  icon: Icons.format_list_bulleted_rounded,
                  label: 'list'.tr(),
                  selected: _navIndex == 0,
                  onTap: () => _onNavTap(0),
                ),
                _SideNavItem(
                  key: _favoritesNavKey,
                  icon: Icons.favorite_rounded,
                  label: 'favorites'.tr(),
                  selected: _navIndex == 1,
                  onTap: () => _onNavTap(1),
                ),
                // Center button
                _SideFuelNavItem(
                  key: _fuelSelectorNavKey,
                  iconColor: provider.selectedFuelType.color,
                  label: provider.selectedFuelType.getLocalizedName(provider.selectedCountry),
                  onTap: () => _onNavTap(2),
                ),
                _SideNavItem(
                  key: _mapNavKey,
                  icon: Icons.map_outlined,
                  label: 'map'.tr(),
                  selected: _navIndex == 3,
                  onTap: () => _onNavTap(3),
                ),
                Consumer<UpdateService>(
                  builder: (context, updateService, _) {
                    return _SideNavItem(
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
          ),
        );
      },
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
    return Consumer<AnnouncementsProvider>(
      builder: (context, provider, _) {
        final hasUnseen = provider.unseenAnnouncements.isNotEmpty;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              color: theme.colorScheme.onSurfaceVariant,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DiscountsScreen(),
                  ),
                );
              },
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(CupertinoIcons.gift),
                  color: theme.colorScheme.onSurfaceVariant,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AnnouncementsScreen(),
                      ),
                    );
                  },
                ),
                if (hasUnseen)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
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
                  provider.selectedFuelType.getLocalizedName(provider.selectedCountry),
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
                        key: _listNavKey,
                        icon: Icons.format_list_bulleted_rounded,
                        label: 'list'.tr(),
                        selected: _navIndex == 0,
                        onTap: () => _onNavTap(0),
                      ),
                      _NavItem(
                        key: _favoritesNavKey,
                        icon: Icons.favorite_rounded,
                        label: 'favorites'.tr(),
                        selected: _navIndex == 1,
                        onTap: () => _onNavTap(1),
                      ),
                      // Spacer for the center button
                      const Expanded(child: SizedBox()),
                      _NavItem(
                        key: _mapNavKey,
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
                      key: _fuelSelectorNavKey,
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
    super.key,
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

  const _FuelNavItem({super.key, required this.iconColor, required this.onTap});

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

// ── Sidebar nav item ───────────────────────────────────────────────────────

class _SideNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool hasBadge;
  final VoidCallback onTap;

  const _SideNavItem({
    super.key,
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
                padding: EdgeInsets.symmetric(horizontal: selected ? 20 : 16, vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withAlpha(40)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Badge(
                  isLabelVisible: hasBadge,
                  backgroundColor: Colors.redAccent,
                  smallSize: 8,
                  child: Icon(icon, size: 28, color: color),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sidebar fuel selector nav item (centre) ────────────────────────────────

class _SideFuelNavItem extends StatelessWidget {
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _SideFuelNavItem({
    super.key,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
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
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: iconColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── KeepAlive Wrapper for PageView ───────────────────────────────────────────

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
