/// Shared fuel type picker bottom sheet
library;

import 'package:flutter/material.dart';
import '../models/fuel_type.dart';
import '../providers/gas_stations_provider.dart';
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
  }
}

// --- Public entry point ---

Future<void> showFuelPickerSheet(BuildContext context, GasStationsProvider provider) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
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

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(
              'fuel_picker_title'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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
            (entry) => _buildCategory(context, entry.key, entry.value),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    _FuelCategory category,
    List<FuelType> fuels,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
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
                ),
              ),
              Text(
                category.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Fuel cards
          ...fuels.map((fuel) => _buildFuelRow(context, fuel, category)),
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

    return GestureDetector(
      onTap: () {
        provider.setFuelType(fuel);
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withAlpha(20)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color.withAlpha(120) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              fuel.icon,
              size: 20,
              color: isSelected
                  ? color
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fuel.getLocalizedName(provider.selectedCountry),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? color
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    _descriptionOf(fuel),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_rounded, size: 18, color: color)
            else
              const SizedBox(width: 18),
          ],
        ),
      ),
    );
  }
}
