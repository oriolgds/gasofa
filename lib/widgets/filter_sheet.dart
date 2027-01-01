import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/gas_stations_provider.dart';
import '../config/design_tokens.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => FilterSheetState();
}

class FilterSheetState extends State<FilterSheet> {
  // Local state for the price slider before it is committed or applied instantly
  double? _localMinPrice;
  double? _localMaxPrice;
  bool _sliderInitialized = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<GasStationsProvider>();

    final minAvail = provider.globalMinPriceAvailable;
    final maxAvail = provider.globalMaxPriceAvailable;

    if (!_sliderInitialized) {
      _localMinPrice = provider.minPriceFilter ?? minAvail;
      _localMaxPrice = provider.maxPriceFilter ?? maxAvail;
      // Clamp to bounds in case of cached oddities
      if (_localMinPrice! < minAvail) _localMinPrice = minAvail;
      if (_localMaxPrice! > maxAvail) _localMaxPrice = maxAvail;
      if (_localMinPrice! > _localMaxPrice!) _localMinPrice = _localMaxPrice;
      _sliderInitialized = true;
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(
          top: AppDesign.radius(AppDesign.cardRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppDesign.sectionSpacing,
              AppDesign.sectionSpacing,
              AppDesign.screenPadding,
              AppDesign.controlRadius,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'filters_title'.tr(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (provider.activeAdditionalFiltersCount > 0)
                  TextButton(
                    onPressed: () {
                      provider.clearAllFilters();
                      setState(() {
                        _sliderInitialized = false;
                      });
                    },
                    child: Text(
                      'clear_filters'.tr(),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),

          // Scrollable Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppDesign.sectionSpacing,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Opciones Adicionales ---
                  Text(
                    'search_options'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withAlpha(80),
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withAlpha(100),
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          title: Text(
                            'hide_cooperatives'.tr(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            'hide_cooperatives_desc'.tr(),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          value: provider.hideCooperatives,
                          onChanged: (val) => provider.setHideCooperatives(val),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppDesign.rounded(
                              AppDesign.controlRadius,
                            ),
                          ),
                        ),
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: theme.colorScheme.outlineVariant.withAlpha(
                            100,
                          ),
                        ),
                        SwitchListTile.adaptive(
                          title: Text(
                            'open_24h'.tr(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            'open_24h_desc'.tr(),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          value: provider.isOpen24h,
                          onChanged: (val) => provider.setIsOpen24h(val),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppDesign.rounded(
                              AppDesign.controlRadius,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // --- Precio ---
                  Text(
                    'price_range'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (minAvail < maxAvail)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withAlpha(80),
                        borderRadius: AppDesign.rounded(
                          AppDesign.controlRadius,
                        ),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant.withAlpha(
                            100,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          RangeSlider(
                            values: RangeValues(
                              _localMinPrice!,
                              _localMaxPrice!,
                            ),
                            min: minAvail,
                            max: maxAvail,
                            divisions: 100,
                            labels: RangeLabels(
                              _localMinPrice!.toStringAsFixed(3),
                              _localMaxPrice!.toStringAsFixed(3),
                            ),
                            onChanged: (values) {
                              setState(() {
                                _localMinPrice = values.start;
                                _localMaxPrice = values.end;
                              });
                            },
                            onChangeEnd: (values) {
                              // Solo aplicamos el filtro cuando el usuario suelta el slider
                              final isDefault =
                                  (values.start == minAvail &&
                                  values.end == maxAvail);
                              provider.setPriceRange(
                                isDefault ? null : values.start,
                                isDefault ? null : values.end,
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  minAvail.toStringAsFixed(3),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  maxAvail.toStringAsFixed(3),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'not_enough_price_data'.tr(),
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  const SizedBox(height: 28),

                  // --- Marcas ---
                  Text(
                    'brands_title'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer<GasStationsProvider>(
                    builder: (context, prov, _) {
                      final available = prov.availableBrands;
                      if (available.isEmpty) {
                        return Text(
                          'no_brands_available'.tr(),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                      }
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: available.map((brand) {
                          final isSelected = prov.selectedBrands.contains(
                            brand,
                          );
                          return FilterChip(
                            label: Text(brand),
                            selected: isSelected,
                            onSelected: (_) => prov.toggleBrandFilter(brand),
                            backgroundColor: theme
                                .colorScheme
                                .surfaceContainerHighest
                                .withAlpha(100),
                            selectedColor: theme.colorScheme.primaryContainer,
                            checkmarkColor: theme.colorScheme.primary,
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? theme.colorScheme.onPrimaryContainer
                                  : theme.colorScheme.onSurface,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDesign.rounded(
                                AppDesign.chipRadius,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? theme.colorScheme.primaryContainer
                                    : theme.colorScheme.outlineVariant,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            padding: EdgeInsets.only(
              top: AppDesign.controlRadius,
              left: AppDesign.sectionSpacing,
              right: AppDesign.sectionSpacing,
              bottom:
                  MediaQuery.of(context).padding.bottom +
                  AppDesign.sectionSpacing,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withAlpha(10),
                  offset: const Offset(0, -4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                ),
              ),
              child: Text(
                'apply_filters'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showFilterSheet(BuildContext context, GasStationsProvider provider) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ChangeNotifierProvider.value(
      value: provider,
      child: const FilterSheet(),
    ),
  );
}
