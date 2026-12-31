/// Shared fuel type picker bottom sheet
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../config/design_tokens.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import 'fuel_badge.dart';

// --- Fuel category metadata ---

enum _FuelCategory { gasolina, diesel, alternativo }

extension _FuelCategoryExt on _FuelCategory {
  String get label {
    switch (this) {
      case _FuelCategory.gasolina:
        return 'fuel_category_gasolina'.tr();
      case _FuelCategory.diesel:
        return 'fuel_category_diesel'.tr();
      case _FuelCategory.alternativo:
        return 'fuel_category_alternativo'.tr();
    }
  }

  Color get color {
    switch (this) {
      case _FuelCategory.gasolina:
        return const Color(0xFF5B8FC9);
      case _FuelCategory.diesel:
        return const Color(0xFFC49A3C);
      case _FuelCategory.alternativo:
        return const Color(0xFF5EAD7D);
    }
  }

  IconData get icon {
    switch (this) {
      case _FuelCategory.gasolina:
        return Icons.local_gas_station_rounded;
      case _FuelCategory.diesel:
        return Icons.oil_barrel_rounded;
      case _FuelCategory.alternativo:
        return Icons.eco_rounded;
    }
  }
}

_FuelCategory _categoryOf(FuelType fuel) {
  switch (fuel) {
    case FuelType.gasolina95:
    case FuelType.gasolina98:
      return _FuelCategory.gasolina;
    case FuelType.dieselA:
    case FuelType.dieselB:
    case FuelType.dieselPremium:
    case FuelType.gasoilCalefaccio:
      return _FuelCategory.diesel;
    case FuelType.glp:
    case FuelType.gnc:
      return _FuelCategory.alternativo;
  }
}

String _descriptionOf(FuelType fuel) {
  switch (fuel) {
    case FuelType.gasolina95:
      return 'fuel_desc_gasolina_95'.tr();
    case FuelType.gasolina98:
      return 'fuel_desc_gasolina_98'.tr();
    case FuelType.dieselA:
      return 'fuel_desc_diesel_a'.tr();
    case FuelType.dieselB:
      return 'fuel_desc_diesel_b'.tr();
    case FuelType.dieselPremium:
      return 'fuel_desc_diesel_premium'.tr();
    case FuelType.glp:
      return 'fuel_desc_glp'.tr();
    case FuelType.gnc:
      return 'fuel_desc_gnc'.tr();
    case FuelType.gasoilCalefaccio:
      return 'fuel_desc_gasoil_calefaccio'.tr();
  }
}

List<FuelType> _fuelsForCategory(_FuelCategory category) {
  return FuelType.values
      .where((fuel) => _categoryOf(fuel) == category)
      .toList();
}

// --- Public entry point ---

Future<void> showFuelPickerSheet(
  BuildContext context,
  GasStationsProvider provider,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    enableDrag: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => _FuelPickerSheet(provider: provider),
  );
}

// --- Sheet widget ---

class _FuelPickerSheet extends StatefulWidget {
  final GasStationsProvider provider;

  const _FuelPickerSheet({required this.provider});

  @override
  State<_FuelPickerSheet> createState() => _FuelPickerSheetState();
}

class _FuelPickerSheetState extends State<_FuelPickerSheet> {
  late final PageController _pageController;
  late _FuelCategory _category;
  late List<FuelType> _categoryFuels;
  late FuelType _selectedFuel;
  late final Map<_FuelCategory, FuelType> _selections;
  int _pageIndex = 0;
  bool _isApplying = false;
  double _wheelAccumulator = 0;
  DateTime? _lastWheelNavigation;

  @override
  void initState() {
    super.initState();
    _selectedFuel = widget.provider.selectedFuelType;
    _category = _categoryOf(_selectedFuel);
    _categoryFuels = _fuelsForCategory(_category);
    final initialIndex = _categoryFuels.indexOf(_selectedFuel);
    _pageIndex = initialIndex >= 0 ? initialIndex : 0;
    _pageController = PageController(
      initialPage: _pageIndex,
      viewportFraction: 0.88,
    );
    _selections = <_FuelCategory, FuelType>{};
    for (final category in _FuelCategory.values) {
      _selections[category] = _fuelsForCategory(category).first;
    }
    _selections[_category] = _selectedFuel;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changeCategory(_FuelCategory category) {
    if (category == _category) return;

    final fuels = _fuelsForCategory(category);
    final selectedFuel = _selections[category]!;
    final selectedIndex = fuels.indexOf(selectedFuel);
    setState(() {
      _category = category;
      _categoryFuels = fuels;
      _selectedFuel = selectedFuel;
      _pageIndex = selectedIndex >= 0 ? selectedIndex : 0;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(_pageIndex);
    }
  }

  void _selectFuel(FuelType fuel) {
    final index = _categoryFuels.indexOf(fuel);
    if (index < 0) return;

    setState(() {
      _selectedFuel = fuel;
      _selections[_category] = fuel;
      _pageIndex = index;
    });
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: AppDesign.mediumAnimation,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onPageChanged(int index) {
    if (index < 0 || index >= _categoryFuels.length) return;
    setState(() {
      _pageIndex = index;
      _selectedFuel = _categoryFuels[index];
      _selections[_category] = _selectedFuel;
    });
  }

  bool get _isDesktop {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  /// Desktop comfort: the mouse wheel (or a trackpad pan) moves the carousel
  /// to the next/previous fuel instead of scrolling it partially.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      _handleWheelDelta(event.scrollDelta);
    }
  }

  void _onPointerPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    _handleWheelDelta(event.panDelta);
  }

  void _handleWheelDelta(Offset delta) {
    if (!_isDesktop) return;

    // Follow the dominant axis so diagonal trackpad gestures don't cancel out.
    final d = delta.dy.abs() >= delta.dx.abs() ? delta.dy : delta.dx;
    if (d == 0) return;

    final now = DateTime.now();
    if (_lastWheelNavigation != null &&
        now.difference(_lastWheelNavigation!) <
            const Duration(milliseconds: 300)) {
      return;
    }

    _wheelAccumulator += d;
    const threshold = 50.0;
    if (_wheelAccumulator.abs() < threshold) return;

    final currentPage =
        _pageController.hasClients && _pageController.page != null
        ? _pageController.page!.round()
        : _pageIndex;
    final nextIndex = currentPage + (_wheelAccumulator > 0 ? 1 : -1);
    _wheelAccumulator = 0;
    if (nextIndex < 0 || nextIndex >= _categoryFuels.length) return;

    _lastWheelNavigation = now;
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        nextIndex,
        duration: AppDesign.mediumAnimation,
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<bool> _updateFuel(FuelType fuel) async {
    try {
      await widget.provider.setFuelType(fuel);
      return true;
    } catch (error) {
      debugPrint('Unable to update fuel type: $error');
      return false;
    }
  }

  Future<void> _apply() async {
    if (_isApplying) return;
    setState(() => _isApplying = true);
    final updated = await _updateFuel(_selectedFuel);
    if (!mounted) return;
    setState(() => _isApplying = false);
    if (updated) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('fuel_picker_error'.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final dense =
        MediaQuery.orientationOf(context) == Orientation.landscape ||
        screenHeight < 650 ||
        textScale > 1.3;
    final maxCarouselHeight = (screenHeight * 0.32)
        .clamp(110.0, 220.0)
        .toDouble();
    final carouselHeight = ((dense ? 130.0 : 190.0) * textScale)
        .clamp(100.0, maxCarouselHeight)
        .toDouble();
    final verticalGap = dense ? 6.0 : 12.0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(
          top: AppDesign.radius(AppDesign.cardRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDesign.screenPadding,
                dense ? 8 : 16,
                AppDesign.screenPadding,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(theme, dense: dense),
                  SizedBox(height: verticalGap),
                  _buildCategorySelector(theme),
                  SizedBox(height: verticalGap),
                  Listener(
                    onPointerSignal: _onPointerSignal,
                    onPointerPanZoomUpdate: _onPointerPanZoomUpdate,
                    child: SizedBox(
                      height: carouselHeight,
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: _onPageChanged,
                        // On desktop the wheel is handled by _onPointerSignal;
                        // disable the native partial scrolling to avoid fighting it.
                        physics: _isDesktop
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        itemCount: _categoryFuels.length,
                        itemBuilder: (context, index) {
                          return _buildFuelCard(
                            context,
                            _categoryFuels[index],
                            dense: dense,
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: dense ? 6 : 10),
                  _buildPageIndicator(theme),
                  if (!dense) ...[
                    const SizedBox(height: 8),
                    _buildSwipeHint(theme),
                  ],
                ],
              ),
            ),
            _buildFooter(theme, dense: dense),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, {required bool dense}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'fuel_picker_title'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (!dense) ...[
                const SizedBox(height: 4),
                Text(
                  'fuel_picker_subtitle'.tr(),
                  maxLines: 2,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'close'.tr(),
          icon: const Icon(Icons.close_rounded),
          style: IconButton.styleFrom(
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            foregroundColor: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector(ThemeData theme) {
    return SegmentedButton<_FuelCategory>(
      expandedInsets: EdgeInsets.zero,
      segments: _FuelCategory.values.map((category) {
        return ButtonSegment<_FuelCategory>(
          value: category,
          label: Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          icon: Icon(category.icon, size: 18),
        );
      }).toList(),
      selected: {_category},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          _changeCategory(selection.first);
        }
      },
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(0, 46),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildFuelCard(
    BuildContext context,
    FuelType fuel, {
    required bool dense,
  }) {
    final theme = Theme.of(context);
    final isSelected = _selectedFuel == fuel;
    final color = _categoryOf(fuel).color;
    final borderRadius = AppDesign.rounded(AppDesign.cardRadius);

    return Padding(
      key: ValueKey(fuel),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: AnimatedContainer(
            duration: AppDesign.mediumAnimation,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withAlpha(20)
                  : theme.colorScheme.surfaceContainerHighest.withAlpha(120),
              borderRadius: borderRadius,
              border: Border.all(
                color: isSelected
                    ? color.withAlpha(160)
                    : theme.colorScheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(20),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: borderRadius,
              child: InkWell(
                borderRadius: borderRadius,
                onTap: () => _selectFuel(fuel),
                child: Padding(
                  padding: EdgeInsets.all(dense ? 12 : 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FuelBadge(fuel: fuel, size: dense ? 40 : 46),
                          const Spacer(),
                          AnimatedSwitcher(
                            duration: AppDesign.shortAnimation,
                            child: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              key: ValueKey(isSelected),
                              size: 26,
                              color: isSelected
                                  ? color
                                  : theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: dense ? 8 : 12),
                      Text(
                        fuel.getLocalizedName(widget.provider.selectedCountry),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (dense
                                    ? theme.textTheme.titleSmall
                                    : theme.textTheme.titleMedium)
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? color
                                      : theme.colorScheme.onSurface,
                                ),
                      ),
                      if (!dense) ...[
                        const SizedBox(height: 4),
                        Text(
                          _descriptionOf(fuel),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_categoryFuels.length, (index) {
        final isSelected = index == _pageIndex;
        return AnimatedContainer(
          duration: AppDesign.shortAnimation,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isSelected ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isSelected
                ? _category.color
                : theme.colorScheme.outlineVariant,
            borderRadius: AppDesign.rounded(4),
          ),
        );
      }),
    );
  }

  Widget _buildSwipeHint(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.swipe_right_rounded,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'fuel_picker_swipe_hint'.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(ThemeData theme, {required bool dense}) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, dense ? 6 : 8, 20, dense ? 8 : 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withAlpha(70),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _isApplying ? null : () => _apply(),
          icon: _isApplying
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.onPrimary,
                  ),
                )
              : const Icon(Icons.check_rounded, size: 20),
          label: Text('fuel_picker_apply'.tr()),
          style: FilledButton.styleFrom(
            minimumSize: Size.fromHeight(dense ? 44 : 48),
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            ),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
