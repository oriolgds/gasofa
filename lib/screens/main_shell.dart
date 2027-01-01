/// Main shell with bottom navigation bar and tutorial orchestration
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../config/design_tokens.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import '../providers/tutorial_provider.dart';
import '../widgets/fuel_picker_sheet.dart';
import '../widgets/fuel_badge.dart';
import '../widgets/tutorial_overlay.dart';
import 'list_screen.dart';
import 'map_screen.dart';
import 'favorites_screen.dart';
import 'more_menu_screen.dart';
import '../services/update_service.dart';
import '../services/preferences_service.dart';
import '../services/review_service.dart';
import 'station_detail_screen.dart';
import '../providers/announcements_provider.dart';
import 'announcements_screen.dart';
import '../widgets/announcement_modal.dart';
import '../widgets/announcement_overlay.dart';
import '../models/announcement.dart';
import 'discounts_screen.dart';
import '../services/analytics_service.dart';
import '../services/location_service.dart';
import 'package:home_widget/home_widget.dart';

enum AppBarShowcaseTarget { fuel, wallet }

class AppBarShowcaseController extends ChangeNotifier {
  static const Duration expandedDuration = Duration(seconds: 8);
  static const Duration clickedExpandedDuration = Duration(seconds: 2);

  AppBarShowcaseTarget? _expandedTarget;
  Timer? _collapseTimer;

  AppBarShowcaseTarget? get expandedTarget => _expandedTarget;

  void expand(
    AppBarShowcaseTarget target, {
    bool autoCollapse = true,
    Duration? duration,
  }) {
    _collapseTimer?.cancel();
    _expandedTarget = target;
    notifyListeners();
    if (autoCollapse) {
      _collapseTimer = Timer(duration ?? expandedDuration, collapse);
    }
  }

  void collapse() {
    _collapseTimer?.cancel();
    if (_expandedTarget == null) return;
    _expandedTarget = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    super.dispose();
  }
}

Widget _appBarSwitcherLayout(
  Widget? currentChild,
  List<Widget> previousChildren,
) {
  return Stack(
    alignment: Alignment.centerLeft,
    fit: StackFit.expand,
    children: [...previousChildren, ?currentChild],
  );
}

class _AnimatedAppBarButtonShell extends StatelessWidget {
  final bool expanded;
  final double collapsedWidth;
  final double expandedWidth;
  final double collapsedRadius;
  final double expandedRadius;
  final Color collapsedColor;
  final Color expandedColor;
  final Widget child;

  const _AnimatedAppBarButtonShell({
    required this.expanded,
    required this.collapsedWidth,
    required this.expandedWidth,
    required this.collapsedRadius,
    required this.expandedRadius,
    required this.collapsedColor,
    required this.expandedColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: collapsedWidth,
        end: expanded ? expandedWidth : collapsedWidth,
      ),
      duration: AppDesign.mediumAnimation,
      curve: Curves.easeInOutCubic,
      child: child,
      builder: (context, width, child) {
        final widthRange = expandedWidth - collapsedWidth;
        final progress = widthRange.abs() > 0.001
            ? ((width - collapsedWidth) / widthRange).clamp(0.0, 1.0).toDouble()
            : (expanded ? 1.0 : 0.0);
        final radius =
            collapsedRadius + (expandedRadius - collapsedRadius) * progress;
        final color = Color.lerp(collapsedColor, expandedColor, progress)!;

        return SizedBox(
          width: width,
          height: 48,
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _navIndex = 0;
  late final AppBarShowcaseController _showcaseController;
  bool _showcaseInitialized = false;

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
    _showcaseController = AppBarShowcaseController();
    _showcaseController.addListener(_onShowcaseChanged);

    // Add listener to handle tutorial starts/restarts
    context.read<TutorialProvider>().addListener(_onTutorialChanged);
    context.read<AnnouncementsProvider>().addListener(_onAnnouncementsChanged);
    context.read<GasStationsProvider>().addListener(_onLocationErrorChanged);
    context.read<GasStationsProvider>().addListener(_onShowcaseStationsChanged);

    _pageController = PageController(initialPage: _pageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _initializeShowcase();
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

  void _onShowcaseChanged() {
    if (!mounted) return;
    if (_showcaseController.expandedTarget != null) {
      _showcaseInitialized = true;
    }
    setState(() {});
  }

  void _onShowcaseStationsChanged() {
    _initializeShowcase();
  }

  void _initializeShowcase() {
    if (_showcaseInitialized) return;
    final provider = context.read<GasStationsProvider>();
    if (provider.loadingState != LoadingState.loaded) return;

    _showcaseInitialized = true;
    _expandNextShowcaseTarget();
  }

  Future<void> _expandNextShowcaseTarget() async {
    final prefs = await PreferencesService.getInstance();
    if (!mounted) return;
    // Alternate the showcased target on each app start instead of
    // picking it randomly.
    final lastTarget = prefs.lastShowcaseTarget;
    final target = lastTarget == AppBarShowcaseTarget.fuel.name
        ? AppBarShowcaseTarget.wallet
        : AppBarShowcaseTarget.fuel;
    await prefs.setLastShowcaseTarget(target.name);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showcaseController.expand(
          target,
          duration: AppBarShowcaseController.expandedDuration,
        );
      }
    });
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
      context.read<GasStationsProvider>().removeListener(
        _onShowcaseStationsChanged,
      );
    } catch (_) {}
    _showcaseController.removeListener(_onShowcaseChanged);
    _showcaseController.dispose();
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
    return Consumer<TutorialProvider>(
      builder: (context, tutorial, _) {
        final size = MediaQuery.sizeOf(context);
        final isLandscape = size.width > size.height;
        final pageView = PageView(
          physics: const NeverScrollableScrollPhysics(),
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
            _KeepAlivePage(child: FavoritesScreen(isActive: _pageIndex == 1)),
            _KeepAlivePage(
              child: MapScreenRedesigned(
                isActive: _pageIndex == 2,
                mapControlsKey: _mapControlsKey,
              ),
            ),
            const _KeepAlivePage(child: MoreMenuScreen()),
          ],
        );

        final scaffold = Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: _buildAppBar(context),
          body: isLandscape
              ? Row(
                  children: [
                    _buildNavigationRail(context),
                    Expanded(child: pageView),
                  ],
                )
              : pageView,
          // Keep the bottom nav mounted in portrait so station sheets do not
          // resize the map viewport.
          bottomNavigationBar: !isLandscape
              ? _buildNavigationBar(context)
              : null,
        );

        return Stack(
          children: [
            scaffold,
            if (tutorial.isActive) ...[
              () {
                final config = _getTutorialConfig(tutorial.currentStep);
                if (config == null) return const SizedBox.shrink();
                return TutorialOverlayWidget(
                  key: ValueKey(tutorial.currentStep),
                  config: config,
                  stepIndex: tutorial.currentStepIndex,
                  totalSteps: tutorial.totalSteps,
                  onNext: () => tutorial.nextStep(),
                  onSkip: () => tutorial.skipTutorial(),
                  onTargetTapped: () => _handleTutorialTargetTap(tutorial),
                );
              }(),
            ],
          ],
        );
      },
    );
  }

  int get _navigationIndex {
    if (_navIndex == 3) return 2;
    if (_navIndex == 4) return 3;
    return _navIndex;
  }

  void _onNavigationTap(int index) {
    const destinationIndices = [0, 1, 3, 4];
    _onNavTap(destinationIndices[index]);
  }

  AppBar _buildAppBar(BuildContext context) {
    final title = switch (_navIndex) {
      0 => 'Gasofa',
      1 => 'your_favorites'.tr(),
      3 => 'map'.tr(),
      _ => 'more_options'.tr(),
    };
    final target = _showcaseController.expandedTarget;
    final showScreenTitle = target == null;
    final titleStyle =
        Theme.of(context).appBarTheme.titleTextStyle ??
        Theme.of(context).textTheme.titleLarge;
    final announcements = Consumer<AnnouncementsProvider>(
      builder: (context, provider, _) {
        return IconButton(
          tooltip: 'announcements'.tr(),
          icon: Badge(
            isLabelVisible: provider.unseenAnnouncements.isNotEmpty,
            child: const Icon(Icons.card_giftcard_rounded),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AnnouncementsScreen(),
              ),
            );
          },
        );
      },
    );

    return AppBar(
      titleSpacing: 16,
      title: AnimatedOpacity(
        duration: AppDesign.mediumAnimation,
        opacity: showScreenTitle ? 1 : 0,
        child: IgnorePointer(
          ignoring: !showScreenTitle,
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
        ),
      ),
      actions: [
        FuelAppBarButton(
          key: _fuelSelectorNavKey,
          screenTitle: title,
          showcaseController: _showcaseController,
          showTitle: false,
          maxWidth: 180,
        ),
        const SizedBox(width: 12),
        WalletAppBarButton(controller: _showcaseController),
        const SizedBox(width: 12),
        announcements,
      ],
    );
  }

  NavigationDestination _destination({
    required Key key,
    required IconData icon,
    required String label,
    bool hasBadge = false,
    Widget? customIcon,
  }) {
    final iconWidget = customIcon ?? Icon(icon);
    return NavigationDestination(
      key: key,
      icon: Badge(isLabelVisible: hasBadge, child: iconWidget),
      label: label,
    );
  }

  NavigationRailDestination _railDestination({
    required Key key,
    required IconData icon,
    required String label,
    bool hasBadge = false,
    Widget? customIcon,
  }) {
    final iconWidget = customIcon ?? Icon(icon);
    return NavigationRailDestination(
      icon: KeyedSubtree(
        key: key,
        child: Badge(isLabelVisible: hasBadge, child: iconWidget),
      ),
      label: Text(label),
    );
  }

  Widget _buildNavigationBar(BuildContext context) {
    return Consumer2<UpdateService, AnnouncementsProvider>(
      builder: (context, updateService, announcements, _) {
        final provider = context.read<GasStationsProvider>();
        final isLoading =
            provider.loadingState == LoadingState.loading ||
            provider.loadingState == LoadingState.syncing;
        final loadingIndicator = isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null;
        return NavigationBar(
          selectedIndex: _navigationIndex,
          onDestinationSelected: _onNavigationTap,
          destinations: [
            _destination(
              key: _listNavKey,
              icon: Icons.format_list_bulleted_rounded,
              label: 'list'.tr(),
              customIcon: loadingIndicator,
            ),
            _destination(
              key: _favoritesNavKey,
              icon: Icons.favorite_rounded,
              label: 'favorites'.tr(),
            ),
            _destination(
              key: _mapNavKey,
              icon: Icons.map_outlined,
              label: 'map'.tr(),
            ),
            _destination(
              key: _moreNavKey,
              icon: Icons.menu_rounded,
              label: 'more'.tr(),
              hasBadge:
                  updateService.updateAvailable ||
                  announcements.unseenAnnouncements.isNotEmpty,
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavigationRail(BuildContext context) {
    return Consumer2<UpdateService, AnnouncementsProvider>(
      builder: (context, updateService, announcements, _) {
        final provider = context.read<GasStationsProvider>();
        final isLoading =
            provider.loadingState == LoadingState.loading ||
            provider.loadingState == LoadingState.syncing;
        final loadingIndicator = isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null;
        return NavigationRail(
          selectedIndex: _navigationIndex,
          onDestinationSelected: _onNavigationTap,
          labelType: NavigationRailLabelType.all,
          minWidth: 88,
          elevation: 0,
          destinations: [
            _railDestination(
              key: _listNavKey,
              icon: Icons.format_list_bulleted_rounded,
              label: 'list'.tr(),
              customIcon: loadingIndicator,
            ),
            _railDestination(
              key: _favoritesNavKey,
              icon: Icons.favorite_rounded,
              label: 'favorites'.tr(),
            ),
            _railDestination(
              key: _mapNavKey,
              icon: Icons.map_outlined,
              label: 'map'.tr(),
            ),
            _railDestination(
              key: _moreNavKey,
              icon: Icons.menu_rounded,
              label: 'more'.tr(),
              hasBadge:
                  updateService.updateAvailable ||
                  announcements.unseenAnnouncements.isNotEmpty,
            ),
          ],
        );
      },
    );
  }
}

class FuelAppBarButton extends StatefulWidget {
  final String screenTitle;
  final AppBarShowcaseController? showcaseController;
  final double? maxWidth;
  final bool showTitle;

  const FuelAppBarButton({
    super.key,
    required this.screenTitle,
    this.showcaseController,
    this.maxWidth,
    this.showTitle = true,
  });

  @override
  State<FuelAppBarButton> createState() => _FuelAppBarButtonState();
}

class _FuelAppBarButtonState extends State<FuelAppBarButton> {
  static const Duration _expandedDuration = Duration(seconds: 8);
  static const Duration _animationDuration = Duration(milliseconds: 300);

  bool _isExpanded = false;
  bool _hasReachedLoadedState = false;
  bool _isPickerOpen = false;
  Timer? _collapseTimer;
  GasStationsProvider? _stationsProvider;

  @override
  void initState() {
    super.initState();
    _stationsProvider = context.read<GasStationsProvider>();
    if (widget.showcaseController == null) {
      _stationsProvider!.addListener(_onStationsChanged);
      if (_stationsProvider!.loadingState == LoadingState.loaded) {
        _hasReachedLoadedState = true;
        _isExpanded = true;
        _scheduleCollapse();
      }
    }
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    _stationsProvider?.removeListener(_onStationsChanged);
    super.dispose();
  }

  void _onStationsChanged() {
    if (!mounted || _hasReachedLoadedState) return;
    if (_stationsProvider!.loadingState != LoadingState.loaded) return;

    _hasReachedLoadedState = true;
    if (_isPickerOpen) return;

    _collapseTimer?.cancel();
    setState(() => _isExpanded = true);
    _scheduleCollapse();
  }

  void _scheduleCollapse([Duration? duration]) {
    _collapseTimer?.cancel();
    _collapseTimer = Timer(duration ?? _expandedDuration, () {
      if (!mounted || _isPickerOpen) return;
      setState(() => _isExpanded = false);
    });
  }

  Future<void> _showPicker(
    BuildContext context,
    GasStationsProvider provider,
  ) async {
    final showcase = widget.showcaseController;
    _isPickerOpen = true;
    if (showcase == null) {
      _collapseTimer?.cancel();
      setState(() => _isExpanded = true);
    } else {
      showcase.expand(AppBarShowcaseTarget.fuel, autoCollapse: false);
    }
    try {
      await showFuelPickerSheet(context, provider);
    } finally {
      if (mounted) {
        _isPickerOpen = false;
        final collapseDuration =
            AppBarShowcaseController.clickedExpandedDuration;
        if (showcase == null) {
          setState(() => _isExpanded = true);
          _scheduleCollapse(collapseDuration);
        } else {
          showcase.expand(
            AppBarShowcaseTarget.fuel,
            duration: collapseDuration,
          );
        }
      }
    }
  }

  Widget _buildFuelIcon(
    BuildContext context,
    FuelType fuel,
    double size,
    bool showPlaceholder,
  ) {
    final theme = Theme.of(context);
    return AnimatedSwitcher(
      duration: _animationDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: showPlaceholder
          ? Container(
              key: const ValueKey<String>('fuel-placeholder'),
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
            )
          : FuelBadge(
              key: ValueKey<String>('fuel-badge-${fuel.name}'),
              fuel: fuel,
              size: size,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GasStationsProvider>(
      builder: (context, provider, _) {
        final theme = Theme.of(context);
        final fuel = provider.selectedFuelType;
        final showFuelPlaceholder = !provider.isFuelTypeLoaded;
        final label = fuel.getLocalizedName(provider.selectedCountry);
        final titleStyle =
            theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge;
        final showcase = widget.showcaseController;
        final isExpanded = showcase == null
            ? _isExpanded
            : showcase.expandedTarget == AppBarShowcaseTarget.fuel;
        final showScreenTitle =
            widget.showTitle &&
            (showcase == null ||
                showcase.expandedTarget != AppBarShowcaseTarget.wallet);

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth =
                widget.maxWidth ??
                (constraints.hasBoundedWidth ? constraints.maxWidth : 240.0);
            final collapsedWidth = showScreenTitle
                ? math.min(180.0, maxWidth)
                : math.min(48.0, maxWidth);
            final expandedContentWidth = math.max(maxWidth, 120.0);
            final collapsedContentWidth = showScreenTitle ? 180.0 : 48.0;

            return _AnimatedAppBarButtonShell(
              expanded: isExpanded,
              collapsedWidth: collapsedWidth,
              expandedWidth: maxWidth,
              collapsedRadius: 24.0,
              expandedRadius: AppDesign.chipRadius,
              collapsedColor: widget.showTitle
                  ? Colors.transparent
                  : theme.colorScheme.secondaryContainer,
              expandedColor: theme.colorScheme.primaryContainer,
              child: AnimatedSwitcher(
                duration: _animationDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: _appBarSwitcherLayout,
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: isExpanded
                    ? OverflowBox(
                        key: const ValueKey<String>('expanded'),
                        minWidth: expandedContentWidth,
                        maxWidth: expandedContentWidth,
                        minHeight: 48,
                        maxHeight: 48,
                        fit: OverflowBoxFit.deferToChild,
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => _showPicker(context, provider),
                          borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              children: [
                                _buildFuelIcon(
                                  context,
                                  fuel,
                                  26,
                                  showFuelPlaceholder,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    label,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : OverflowBox(
                        key: ValueKey<String>(
                          'collapsed-${showScreenTitle ? 'titled' : 'compact'}',
                        ),
                        minWidth: collapsedContentWidth,
                        maxWidth: collapsedContentWidth,
                        minHeight: 48,
                        maxHeight: 48,
                        fit: OverflowBoxFit.deferToChild,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            if (showScreenTitle) ...[
                              Expanded(
                                child: Text(
                                  widget.screenTitle,
                                  overflow: TextOverflow.ellipsis,
                                  style: titleStyle,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            IconButton.filledTonal(
                              tooltip: label,
                              onPressed: () => _showPicker(context, provider),
                              icon: _buildFuelIcon(
                                context,
                                fuel,
                                24,
                                showFuelPlaceholder,
                              ),
                              style: widget.showTitle
                                  ? null
                                  : IconButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shape: const CircleBorder(),
                                    ),
                            ),
                          ],
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

class WalletAppBarButton extends StatelessWidget {
  final AppBarShowcaseController controller;

  const WalletAppBarButton({super.key, required this.controller});

  void _handleTap(BuildContext context) {
    if (controller.expandedTarget == AppBarShowcaseTarget.wallet) {
      controller.collapse();
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const DiscountsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isExpanded =
            controller.expandedTarget == AppBarShowcaseTarget.wallet;
        const expandedWidth = 184.0;
        const collapsedWidth = 48.0;

        return _AnimatedAppBarButtonShell(
          expanded: isExpanded,
          collapsedWidth: collapsedWidth,
          expandedWidth: expandedWidth,
          collapsedRadius: 24.0,
          expandedRadius: AppDesign.chipRadius,
          collapsedColor: theme.colorScheme.secondaryContainer,
          expandedColor: theme.colorScheme.secondaryContainer,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: _appBarSwitcherLayout,
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: isExpanded
                ? OverflowBox(
                    key: const ValueKey<String>('wallet-expanded'),
                    minWidth: expandedWidth,
                    maxWidth: expandedWidth,
                    minHeight: 48,
                    maxHeight: 48,
                    fit: OverflowBoxFit.deferToChild,
                    alignment: Alignment.centerLeft,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _handleTap(context),
                      icon: const Icon(Icons.account_balance_wallet_rounded),
                      label: Text(
                        'my_discounts'.tr(),
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: theme.colorScheme.onSecondaryContainer,
                        iconColor: theme.colorScheme.onSecondaryContainer,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                        ),
                        elevation: 0,
                      ),
                    ),
                  )
                : OverflowBox(
                    key: const ValueKey<String>('wallet-collapsed'),
                    minWidth: collapsedWidth,
                    maxWidth: collapsedWidth,
                    minHeight: 48,
                    maxHeight: 48,
                    fit: OverflowBoxFit.deferToChild,
                    alignment: Alignment.centerLeft,
                    child: IconButton.filledTonal(
                      tooltip: 'my_discounts'.tr(),
                      onPressed: () => _handleTap(context),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: const CircleBorder(),
                      ),
                    ),
                  ),
          ),
        );
      },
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
