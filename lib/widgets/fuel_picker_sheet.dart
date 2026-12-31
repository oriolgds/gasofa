/// Shared fuel type picker bottom sheet
library;

import 'package:material_ui/material_ui.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
import '../config/design_tokens.dart';
import 'package:easy_localization/easy_localization.dart';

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
        return const Color(0xFF5B8FC9); // blue
      case _FuelCategory.diesel:
        return const Color(0xFFC49A3C); // amber
      case _FuelCategory.alternativo:
        return const Color(0xFF5EAD7D); // green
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

// --- Public entry point ---

Future<void> showFuelPickerSheet(
  BuildContext context,
  GasStationsProvider provider,
) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    showDragHandle: false,
    builder: (context) => _FuelPickerSheet(provider: provider),
  );
}

// --- Sheet widget ---

class _FuelPickerSheet extends StatelessWidget {
  final GasStationsProvider provider;

  const _FuelPickerSheet({required this.provider});

  @override
  Widget build(BuildContext context) {
    // Group fuels by category
    final groups = <_FuelCategory, List<FuelType>>{};
    for (final fuel in FuelType.values) {
      final cat = _categoryOf(fuel);
      groups.putIfAbsent(cat, () => []).add(fuel);
    }

    final size = MediaQuery.sizeOf(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // Determine columns: wide screens (>900px) get 3, medium (>600px) or landscape get 2, others 1.
    int crossAxisCount = 1;
    if (size.width > 900) {
      crossAxisCount = 3;
    } else if (size.width > 600 || (isLandscape && size.width > 450)) {
      crossAxisCount = 2;
    }

    return Container(
      constraints: BoxConstraints(maxHeight: size.height * 0.85),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(
          top: AppDesign.radius(AppDesign.cardRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withAlpha(150),
                borderRadius: AppDesign.rounded(2.5),
              ),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppDesign.screenPadding,
                      0,
                      AppDesign.screenPadding,
                      4,
                    ),
                    child: Text(
                      'fuel_picker_title'.tr(),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppDesign.screenPadding,
                      0,
                      AppDesign.screenPadding,
                      AppDesign.controlRadius,
                    ),
                    child: Text(
                      'fuel_picker_subtitle'.tr(),
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),

                  // Categories
                  ...groups.entries.map(
                    (entry) => _buildCategory(
                      context,
                      entry.key,
                      entry.value,
                      crossAxisCount,
                    ),
                  ),

                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    _FuelCategory category,
    List<FuelType> fuels,
    int crossAxisCount,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDesign.screenPadding,
        0,
        AppDesign.screenPadding,
        AppDesign.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category label
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: category.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: category.color.withAlpha(80),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              Text(
                category.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Responsive Fuel items grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: fuels.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: 76, // Fixed uniform height
              crossAxisSpacing: 12,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              return _buildFuelRow(context, fuels[index], category);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFuelRow(
    BuildContext context,
    FuelType fuel,
    _FuelCategory category,
  ) {
    final isSelected = provider.selectedFuelType == fuel;
    final color = category.color;
    final theme = Theme.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        provider.setFuelType(fuel);
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withAlpha(20)
              : theme.colorScheme.surfaceContainerHighest.withAlpha(150),
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          border: Border.all(
            color: isSelected
                ? color.withAlpha(140)
                : theme.colorScheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              fuel.icon,
              size: 22,
              color: isSelected ? color : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fuel.getLocalizedName(provider.selectedCountry),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected ? color : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _descriptionOf(fuel),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.1,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isSelected)
              Icon(Icons.check_circle_rounded, size: 20, color: color)
            else
              const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}
