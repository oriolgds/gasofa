/// Main shell with bottom navigation bar and tutorial orchestration
library;

import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/tutorial_provider.dart';
import '../providers/route_provider.dart';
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
import 'package:cupertino_ui/cupertino_ui.dart';
import '../providers/announcements_provider.dart';
import 'announcements_screen.dart';
import '../widgets/announcement_modal.dart';
import '../widgets/announcement_overlay.dart';
import '../models/announcement.dart';
import 'discounts_screen.dart';
import '../services/analytics_service.dart';
import '../services/location_service.dart';
import 'package:home_widget/home_widget.dart';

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
  final GlobalKey _fuelSelectorNavKey = GlobalKey(
    debugLabel: 'fuelSelectorNav',
  );
  final GlobalKey _mapNavKey = GlobalKey(debugLabel: 'mapNav');
  final GlobalKey _moreNavKey = GlobalKey(debugLabel: 'moreNav');
  final GlobalKey _mapControlsKey = GlobalKey(debugLabel: 'mapControls');
  final GlobalKey _firstStationCardKey = GlobalKey(
    debugLabel: 'firstStationCard',
  );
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
  String? _lastLocationError;

  @override
  void initState() {
    super.initState();
    // Add listener to handle tutorial starts/restarts
    context.read<TutorialProvider>().addListener(_onTutorialChanged);
    context.read<AnnouncementsProvider>().addListener(_onAnnouncementsChanged);
    context.read<GasStationsProvider>().addListener(_onLocationErrorChanged);

    _pageController = PageController(initialPage: _pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadInitialData();
      _checkWidgetLaunch();
    });

    if (!kIsWeb) {
      HomeWidget.widgetClicked.listen(_handleWidgetUri);
    }
  }

  Future<void> _checkWidgetLaunch() async {
    if (kIsWeb) return;
    try {
      final uri = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (uri != null) {
        _handleWidgetUri(uri);
      }
    } catch (e) {
      debugPrint("Error checking widget launch: $e");
    }
  }

  void _handleWidgetUri(Uri? uri) {
    if (uri != null && uri.host == 'station') {
      final stationId = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.first
          : null;
      if (stationId != null) {
        final provider = context.read<GasStationsProvider>();

        void navigateToStation() {
          try {
            final station = provider.stations.firstWhere(
              (s) => s.id == stationId,
            );
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    StationDetailScreen(station: station, showTutorial: false),
              ),
            );
          } catch (e) {
            debugPrint('Station not found for widget click: $stationId');
          }
        }

        bool isDataLoading() =>
            provider.loadingState == LoadingState.loading ||
            provider.loadingState == LoadingState.syncing;

        if (isDataLoading() || provider.stations.isEmpty) {
          late VoidCallback listener;
          listener = () {
            if (!isDataLoading() && provider.stations.isNotEmpty) {
              provider.removeListener(listener);
              navigateToStation();
            }
          };
          provider.addListener(listener);
        } else {
          navigateToStation();
        }
      }
    }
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

  void _onLocationErrorChanged() {
    if (!mounted) return;
    final provider = context.read<GasStationsProvider>();
    final error = provider.locationError;

    if (error != null && error != _lastLocationError) {
      _showLocationErrorSnackBar(error);
    }
    _lastLocationError = error;
  }

  void _showLocationErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80), // Above bottom nav
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(
          0xFFE57373,
        ), // AppColors.priceHigh equivalent
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'settings'.tr(),
          textColor: Colors.white,
          onPressed: () {
            LocationService().openLocationSettings();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Provider might been already disposed during shutdown
    try {
      context.read<TutorialProvider>().removeListener(_onTutorialChanged);
      context.read<AnnouncementsProvider>().removeListener(
        _onAnnouncementsChanged,
      );
      context.read<GasStationsProvider>().removeListener(
        _onLocationErrorChanged,
      );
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
    } else if (tutorial.isActive &&
        tutorial.currentStep == TutorialStep.tapStation) {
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
    await provider.performOptimizedInitialLoad();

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
    _logPageViewForIndex(index);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(_pageIndex);
    }
  }

  void _logPageViewForIndex(int index) {
    switch (index) {
      case 0:
        AnalyticsService.logPageView('list');
        break;
      case 1:
        AnalyticsService.logPageView('map');
        break;
      case 3:
        AnalyticsService.logPageView('favorites');
        break;
      case 4:
        AnalyticsService.logPageView('more_menu');
        break;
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
    return Consumer2<TutorialProvider, RouteProvider>(
      builder: (context, tutorial, routeProvider, _) {
        final size = MediaQuery.sizeOf(context);
        final isLandscape = size.width > size.height;
        final shouldHideBottomNav =
            _hideBottomNav || routeProvider.routeMode != RouteMode.none;

        final contentStack = Stack(
          children: [
            PageView(
              physics: _navIndex == 3
                  ? const NeverScrollableScrollPhysics()
                  : null,
              controller: _pageController,
              onPageChanged: (index) {
                int newNavIndex = index;
                if (index == 2) newNavIndex = 3;
                if (index == 3) newNavIndex = 4;
                if (_navIndex != newNavIndex) {
                  setState(() => _navIndex = newNavIndex);
                  _logPageViewForIndex(newNavIndex);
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
                    isActive: _pageIndex == 2,
                    mapControlsKey: _mapControlsKey,
                    onStationSelected: (isSelected) {
                      // Only hide the bottom nav in portrait; in landscape the
                      // side nav is always visible and the bottom nav doesn't exist.
                      if (mounted &&
                          _hideBottomNav != isSelected &&
                          !isLandscape) {
                        setState(() => _hideBottomNav = isSelected);
                      } else if (mounted && isLandscape && _hideBottomNav) {
                        // Reset when switching back to landscape
                        setState(() => _hideBottomNav = false);
                      }
                    },
                  ),
                ),
                const _KeepAlivePage(child: MoreMenuScreen()),
              ],
            ),

            // Persistent Top Bar / Header — only in portrait
            if (!isLandscape && _navIndex != 4) _buildPersistentTopBar(context),

            if (!isLandscape)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: 0,
                right: 0,
                bottom: shouldHideBottomNav ? -120 : 0,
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
                    onTargetTapped: () => _handleTutorialTargetTap(tutorial),
                  );
                }
                return const SizedBox.shrink();
              }(),
            ],
          ],
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Row(
            children: [
              isLandscape ? _buildSideNav(context) : const SizedBox.shrink(),
              Expanded(child: contentStack),
            ],
          ),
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
            // Use margin instead of Padding so the shadow can
            // overflow to the right without being clipped.
            margin: const EdgeInsets.only(top: 12, bottom: 12, left: 12),
            width: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withAlpha(240),
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(
                    theme.brightness == Brightness.dark ? 70 : 25,
                  ),
                  blurRadius: 24,
                  offset: const Offset(4, 0),
                ),
              ],
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withAlpha(60),
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _NavItem(
                    key: _listNavKey,
                    icon: Icons.format_list_bulleted_rounded,
                    customIcon:
                        (provider.loadingState == LoadingState.loading ||
                            provider.loadingState == LoadingState.syncing)
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _navIndex == 0
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        : null,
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
                  // Fuel selector
                  _FuelNavItem(
                    key: _fuelSelectorNavKey,
                    iconColor: provider.selectedFuelType.color,
                    onTap: () => _onNavTap(2),
                  ),
                  _NavItem(
                    key: _mapNavKey,
                    icon: Icons.map_outlined,
                    label: 'map'.tr(),
                    selected: _navIndex == 3,
                    onTap: () => _onNavTap(3),
                  ),
                  Consumer2<UpdateService, AnnouncementsProvider>(
                    builder:
                        (context, updateService, announcementsProvider, _) {
                          final hasUnseen = announcementsProvider
                              .unseenAnnouncements
                              .isNotEmpty;
                          return _NavItem(
                            key: _moreNavKey,
                            icon: Icons.menu_rounded,
                            label: 'more'.tr(),
                            selected: _navIndex == 4,
                            hasBadge:
                                updateService.updateAvailable || hasUnseen,
                            onTap: () => _onNavTap(4),
                          );
                        },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPersistentTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final topPadding = MediaQuery.of(context).padding.top;
    final isFixed = _navIndex == 0 || _navIndex == 1 || _navIndex == 3;
    final isMap = _navIndex == 3;

    if (!isFixed) {
      // Keep it floating to maximize view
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
          filter: ImageFilter.blur(
            sigmaX: isMap ? 0 : 12,
            sigmaY: isMap ? 0 : 12,
          ),
          child: Container(
            padding: EdgeInsets.only(
              top: topPadding + (isMap ? 8 : 0),
              left: 20,
              right: 20,
              bottom: isMap ? 0 : 12,
            ),
            decoration: BoxDecoration(
              color: isMap
                  ? Colors.transparent
                  : theme.scaffoldBackgroundColor.withAlpha(200),
              border: Border(
                bottom: BorderSide(
                  color: isMap
                      ? Colors.transparent
                      : theme.colorScheme.outlineVariant.withAlpha(60),
                  width: isMap ? 0 : 1,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isMap) const SizedBox(height: 8),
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
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withAlpha(235),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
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
                  provider.selectedFuelType.getLocalizedName(
                    provider.selectedCountry,
                  ),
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
                        customIcon:
                            (provider.loadingState == LoadingState.loading ||
                                provider.loadingState == LoadingState.syncing)
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _navIndex == 0
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            : null,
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
  final Widget? customIcon;

  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    this.hasBadge = false,
    required this.onTap,
    this.customIcon,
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
                  child: customIcon ?? Icon(icon, size: 24, color: color),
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
