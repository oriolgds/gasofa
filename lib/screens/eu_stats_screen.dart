import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/eu_stats_provider.dart';
import '../providers/tutorial_provider.dart';
import '../models/eu_stat.dart';
import '../widgets/tutorial_overlay.dart';
import 'package:easy_localization/easy_localization.dart';

/// Helper to hold both with-taxes and without-taxes data for a country.
class _CountryStatPair {
  final EuStat withTaxes;
  final EuStat withoutTaxes;

  const _CountryStatPair({required this.withTaxes, required this.withoutTaxes});
}

class EuStatsScreen extends StatefulWidget {
  final bool showTutorial;
  const EuStatsScreen({super.key, this.showTutorial = false});

  @override
  State<EuStatsScreen> createState() => _EuStatsScreenState();
}

class _EuStatsScreenState extends State<EuStatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _fuelTabController;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _statsContentKey = GlobalKey(debugLabel: 'euStatsContent');
  bool _isAscending = false;
  int _previousFuelIndex = 0;
  bool _showTutorialOverlay = false;

  @override
  void initState() {
    super.initState();
    _fuelTabController = TabController(length: 2, vsync: this);
    _fuelTabController.addListener(() {
      if (_fuelTabController.indexIsChanging) return;
      if (_fuelTabController.index != _previousFuelIndex) {
        setState(() {
          _previousFuelIndex = _fuelTabController.index;
        });
        // Smoothly scroll back to top when switching fuel type
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      }
    });

    // Show tutorial overlay after a delay
    if (widget.showTutorial) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          setState(() => _showTutorialOverlay = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _fuelTabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Merge both lists by country name into pairs
  List<_CountryStatPair> _mergeStats(
    List<EuStat> withTaxes,
    List<EuStat> withoutTaxes,
  ) {
    final withTaxesMap = {for (final s in withTaxes) s.countryName: s};
    final pairs = <_CountryStatPair>[];
    for (final wo in withoutTaxes) {
      final wt = withTaxesMap[wo.countryName];
      if (wt != null) {
        pairs.add(_CountryStatPair(withTaxes: wt, withoutTaxes: wo));
      }
    }
    return pairs;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<EuStatsProvider>();
    final tutorial = context.read<TutorialProvider>();

    // Always return a Stack — toggling overlay via Visibility preserves widget tree
    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            title: Text('eu_stats_title'.tr()),
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: theme.colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            actions: [
              IconButton(
                onPressed: () => setState(() => _isAscending = !_isAscending),
                icon: Icon(
                  _isAscending ? Icons.south_rounded : Icons.north_rounded,
                  color: theme.colorScheme.primary,
                ),
                tooltip: _isAscending
                    ? 'sort_ascending'.tr()
                    : 'sort_descending'.tr(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.error != null
              ? _buildErrorView(provider, theme)
              : Column(
                  key: _statsContentKey,
                  children: [
                    _buildFuelTabs(theme),
                    Expanded(child: _buildAnimatedStatsList(provider, theme)),
                  ],
                ),
        ),

        // Tutorial overlay — always in the tree, shown/hidden via Visibility
        if (widget.showTutorial)
          Visibility(
            visible: _showTutorialOverlay,
            maintainState: true,
            child: IgnorePointer(
              ignoring: !_showTutorialOverlay,
              child: TutorialOverlayWidget(
                config: TutorialStepConfig(
                  targetKey: _statsContentKey,
                  titleKey: 'tutorial_step_eu_stats_page_title',
                  descriptionKey: 'tutorial_step_eu_stats_page_desc',
                  shape: SpotlightShape.roundedRect,
                  padding: 12,
                  tooltipAlign: TooltipAlign.above,
                  requireTapOnTarget: false,
                ),
                stepIndex: tutorial.currentStepIndex,
                totalSteps: tutorial.totalSteps,
                onNext: () {
                  setState(() => _showTutorialOverlay = false);
                  tutorial.completeTutorial();
                  Navigator.pop(context);
                },
                onSkip: () {
                  setState(() => _showTutorialOverlay = false);
                  tutorial.skipTutorial();
                  Navigator.pop(context);
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentStatsList(EuStatsProvider provider, ThemeData theme) {
    final pairs = _mergeStats(
      provider.statsWithTaxes,
      provider.statsWithoutTaxes,
    );
    final isGasoline = _fuelTabController.index == 0;
    return _buildStatsList(pairs, isGasoline, provider.reportDate, theme);
  }

  Widget _buildAnimatedStatsList(EuStatsProvider provider, ThemeData theme) {
    final isGasoline = _fuelTabController.index == 0;
    // Direction: going right (0→1 = diesel) slides new content in from right.
    // Going left (1→0 = gasoline) slides new content in from left.
    final slideDirection = isGasoline ? -1.0 : 1.0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 380),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        // Determine if this child is the incoming or outgoing one
        final isIncoming = child.key == ValueKey(isGasoline);
        final offsetIn = Tween<Offset>(
          begin: Offset(isIncoming ? slideDirection : -slideDirection, 0),
          end: Offset.zero,
        ).animate(animation);
        final offsetOut = Tween<Offset>(
          begin: Offset.zero,
          end: Offset(-slideDirection, 0),
        ).animate(animation);
        return SlideTransition(
          position: isIncoming ? offsetIn : offsetOut,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(isGasoline),
        child: _buildCurrentStatsList(provider, theme),
      ),
    );
  }

  Widget _buildErrorView(EuStatsProvider provider, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'could_not_load_data'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.fetchData(),
              icon: const Icon(Icons.refresh),
              label: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelTabs(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 8),
      child: TabBar(
        controller: _fuelTabController,
        onTap: (_) => setState(() {}),
        isScrollable: false,
        dividerColor: Colors.transparent,
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3.5,
        indicatorSize: TabBarIndicatorSize.label,
        labelPadding: const EdgeInsets.only(bottom: 8),
        labelColor: theme.colorScheme.primary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 16,
          letterSpacing: 0.8,
        ),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant.withAlpha(140),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        tabs: [
          Tab(text: 'gasoline_95'.tr()),
          Tab(text: 'diesel'.tr()),
        ],
      ),
    );
  }

  Widget _buildTaxLegend(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(100),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 12.5,
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: 'final_price'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  TextSpan(text: 'includes_taxes'.tr()),
                  TextSpan(
                    text: 'net_price'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextSpan(text: 'cost_before_taxes'.tr()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(String date, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withAlpha(60),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(60)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 15,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'official_bulletin'.tr(args: [date]),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsList(
    List<_CountryStatPair> pairs,
    bool isGasoline,
    String? reportDate,
    ThemeData theme,
  ) {
    if (pairs.isEmpty) {
      return Center(child: Text('no_data_available'.tr()));
    }

    final sortedPairs = List<_CountryStatPair>.from(pairs);
    sortedPairs.sort((a, b) {
      final valA = isGasoline
          ? a.withTaxes.gasoline95Price
          : a.withTaxes.dieselPrice;
      final valB = isGasoline
          ? b.withTaxes.gasoline95Price
          : b.withTaxes.dieselPrice;
      return _isAscending ? valA.compareTo(valB) : valB.compareTo(valA);
    });

    final prices = sortedPairs
        .map(
          (e) => isGasoline
              ? e.withTaxes.gasoline95Price
              : e.withTaxes.dieselPrice,
        )
        .toList();
    final maxPrice = prices.isNotEmpty
        ? prices.reduce((a, b) => a > b ? a : b)
        : 1.0;
    final displayMaxPrice = maxPrice > 0 ? maxPrice : 1.0;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: sortedPairs.length + 2, // +2 for legend + date banner
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildTaxLegend(theme);
        }
        if (index == 1) {
          if (reportDate == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildInfoBanner(reportDate, theme),
          );
        }

        final realIndex = index - 2;
        final pair = sortedPairs[realIndex];
        final priceWithTaxes = isGasoline
            ? pair.withTaxes.gasoline95Price
            : pair.withTaxes.dieselPrice;
        final priceWithoutTaxes = isGasoline
            ? pair.withoutTaxes.gasoline95Price
            : pair.withoutTaxes.dieselPrice;
        final taxPercentage = pair.withTaxes.getTaxPercentage(
          pair.withoutTaxes,
          isGasoline: isGasoline,
        );
        final isSpain = pair.withTaxes.countryName == 'Spain';
        final rank = realIndex + 1;

        final normalizedPercentage = (priceWithTaxes / displayMaxPrice).clamp(
          0.0,
          1.0,
        );

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSpain
                ? theme.colorScheme.primaryContainer.withAlpha(200)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSpain
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant.withAlpha(100),
              width: isSpain ? 2 : 1,
            ),
            boxShadow: [
              if (isSpain)
                BoxShadow(
                  color: theme.colorScheme.primary.withAlpha(40),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Country name row
              Row(
                children: [
                  Text(
                    '$rank. ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSpain
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    pair.withTaxes.flagEmoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pair.withTaxes.localizedName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: isSpain ? FontWeight.w800 : FontWeight.w600,
                        color: isSpain
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Prices row
              Row(
                children: [
                  // With taxes (final price)
                  Expanded(
                    flex: 11,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'final_price_label'.tr(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                      .withAlpha(180)
                                : theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          priceWithTaxes > 0.0
                              ? '${priceWithTaxes.toStringAsFixed(3)} €'
                              : 'N/A',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Divider
                  Container(
                    height: 36,
                    width: 1,
                    color: isSpain
                        ? theme.colorScheme.onPrimaryContainer.withAlpha(60)
                        : theme.colorScheme.outlineVariant.withAlpha(120),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),

                  // Without taxes (net price)
                  Expanded(
                    flex: 9,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'net_price_label'.tr(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                      .withAlpha(180)
                                : theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          priceWithoutTaxes > 0.0
                              ? '${priceWithoutTaxes.toStringAsFixed(3)} €'
                              : 'N/A',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                      .withAlpha(200)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Divider
                  Container(
                    height: 36,
                    width: 1,
                    color: isSpain
                        ? theme.colorScheme.onPrimaryContainer.withAlpha(60)
                        : theme.colorScheme.outlineVariant.withAlpha(120),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                  ),

                  // Tax Percentage
                  Expanded(
                    flex: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'taxes'.tr(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                      .withAlpha(180)
                                : theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          taxPercentage > 0.0
                              ? '${taxPercentage.toStringAsFixed(1)}%'
                              : 'N/A',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isSpain
                                ? theme.colorScheme.onPrimaryContainer
                                      .withAlpha(200)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Progress bar (based on with-taxes price)
              LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        height: 6,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        height: 6,
                        width: constraints.maxWidth * normalizedPercentage,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isSpain
                                ? [
                                    theme.colorScheme.primary,
                                    theme.colorScheme.secondary,
                                  ]
                                : [
                                    theme.colorScheme.primary.withAlpha(150),
                                    theme.colorScheme.primary.withAlpha(200),
                                  ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
