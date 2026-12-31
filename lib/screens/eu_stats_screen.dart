import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/design_tokens.dart';
import '../models/eu_stat.dart';
import '../providers/eu_stats_provider.dart';
import '../providers/tutorial_provider.dart';
import '../widgets/app_ui.dart';
import '../widgets/tutorial_overlay.dart';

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
        AppScreen(
          title: 'eu_stats_title'.tr(),
          backgroundColor: theme.scaffoldBackgroundColor,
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
          body: _buildBody(provider, theme),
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

  Widget _buildBody(EuStatsProvider provider, ThemeData theme) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return _buildErrorView(provider);
    }
    return Column(
      key: _statsContentKey,
      children: [
        _buildFuelTabs(theme),
        Expanded(child: _buildAnimatedStatsList(provider, theme)),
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

  Widget _buildErrorView(EuStatsProvider provider) {
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: 'could_not_load_data'.tr(),
      message: provider.error,
      action: FilledButton.icon(
        onPressed: () => provider.fetchData(),
        icon: const Icon(Icons.refresh),
        label: Text('retry'.tr()),
      ),
    );
  }

  Widget _buildFuelTabs(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        4,
        AppDesign.screenPadding,
        8,
      ),
      child: TabBar(
        controller: _fuelTabController,
        onTap: (_) => setState(() {}),
        isScrollable: false,
        dividerColor: Colors.transparent,
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelPadding: const EdgeInsets.only(bottom: 8),
        labelColor: theme.colorScheme.primary,
        labelStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        tabs: [
          Tab(text: 'gasoline_95'.tr()),
          Tab(text: 'diesel'.tr()),
        ],
      ),
    );
  }

  Widget _buildTaxLegend(ThemeData theme) {
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.4,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        0,
        AppDesign.screenPadding,
        12,
      ),
      child: AppCard(
        color: theme.colorScheme.surfaceContainerHighest,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  style: textStyle,
                  children: [
                    TextSpan(
                      text: 'final_price'.tr(),
                      style: textStyle?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    TextSpan(text: 'includes_taxes'.tr()),
                    TextSpan(
                      text: 'net_price'.tr(),
                      style: textStyle?.copyWith(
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
      ),
    );
  }

  Widget _buildInfoBanner(String date, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        0,
        AppDesign.screenPadding,
        8,
      ),
      child: AppCard(
        color: theme.colorScheme.primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'official_bulletin'.tr(args: [date]),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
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
      return EmptyState(
        icon: Icons.bar_chart_rounded,
        title: 'no_data_available'.tr(),
      );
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
      padding: EdgeInsets.only(bottom: AppDesign.sectionSpacing),
      itemCount: sortedPairs.length + 2, // +2 for legend + date banner
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildTaxLegend(theme);
        }
        if (index == 1) {
          if (reportDate == null) return const SizedBox.shrink();
          return _buildInfoBanner(reportDate, theme);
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
        final normalizedPercentage = (priceWithTaxes / displayMaxPrice)
            .clamp(0.0, 1.0)
            .toDouble();

        return _buildStatCard(
          theme: theme,
          pair: pair,
          rank: rank,
          isSpain: isSpain,
          priceWithTaxes: priceWithTaxes,
          priceWithoutTaxes: priceWithoutTaxes,
          taxPercentage: taxPercentage,
          normalizedPercentage: normalizedPercentage,
        );
      },
    );
  }

  Widget _buildStatCard({
    required ThemeData theme,
    required _CountryStatPair pair,
    required int rank,
    required bool isSpain,
    required double priceWithTaxes,
    required double priceWithoutTaxes,
    required double taxPercentage,
    required double normalizedPercentage,
  }) {
    final primaryTextColor = isSpain
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface;
    final secondaryTextColor = isSpain
        ? theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.72)
        : theme.colorScheme.onSurfaceVariant;
    final accentColor = isSpain
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.primary;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        0,
        AppDesign.screenPadding,
        12,
      ),
      child: AppCard(
        color: isSpain
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerLow,
        padding: AppDesign.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '$rank. ',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: secondaryTextColor,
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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: isSpain ? FontWeight.w800 : FontWeight.w600,
                      color: primaryTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 11,
                  child: _buildStatValue(
                    theme,
                    label: 'final_price_label'.tr(),
                    value: priceWithTaxes > 0.0
                        ? '${priceWithTaxes.toStringAsFixed(3)} €'
                        : 'N/A',
                    labelColor: secondaryTextColor,
                    valueColor: accentColor,
                    prominent: true,
                  ),
                ),
                _buildStatDivider(theme, isSpain),
                Expanded(
                  flex: 9,
                  child: _buildStatValue(
                    theme,
                    label: 'net_price_label'.tr(),
                    value: priceWithoutTaxes > 0.0
                        ? '${priceWithoutTaxes.toStringAsFixed(3)} €'
                        : 'N/A',
                    labelColor: secondaryTextColor,
                    valueColor: secondaryTextColor,
                  ),
                ),
                _buildStatDivider(theme, isSpain),
                Expanded(
                  flex: 8,
                  child: _buildStatValue(
                    theme,
                    label: 'taxes'.tr(),
                    value: taxPercentage > 0.0
                        ? '${taxPercentage.toStringAsFixed(1)}%'
                        : 'N/A',
                    labelColor: secondaryTextColor,
                    valueColor: secondaryTextColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      height: 6,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isSpain
                            ? theme.colorScheme.onPrimaryContainer.withValues(
                                alpha: 0.16,
                              )
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: AppDesign.rounded(3),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      height: 6,
                      width: constraints.maxWidth * normalizedPercentage,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: AppDesign.rounded(3),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatValue(
    ThemeData theme, {
    required String label,
    required String value,
    required Color labelColor,
    required Color valueColor,
    bool prominent = false,
  }) {
    final valueStyle = prominent
        ? theme.textTheme.titleMedium
        : theme.textTheme.titleSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: valueStyle?.copyWith(
            fontWeight: prominent ? FontWeight.w800 : FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider(ThemeData theme, bool isSpain) {
    return Container(
      height: 36,
      width: 1,
      color: isSpain
          ? theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.24)
          : theme.colorScheme.outlineVariant,
      margin: EdgeInsets.symmetric(horizontal: AppDesign.cardPadding.left / 2),
    );
  }
}
