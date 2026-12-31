/// Fuel type selector widget with chips
library;

import 'package:material_ui/material_ui.dart';
import '../models/fuel_type.dart';
import '../models/country.dart';
import '../config/design_tokens.dart';

class FuelTypeSelector extends StatelessWidget {
  final FuelType selectedFuelType;
  final ValueChanged<FuelType> onChanged;
  final Country? currentCountry;

  const FuelTypeSelector({
    super.key,
    required this.selectedFuelType,
    required this.onChanged,
    this.currentCountry,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppDesign.screenPadding),
        itemCount: FuelType.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final fuelType = FuelType.values[index];
          final isSelected = fuelType == selectedFuelType;

          return FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  fuelType.icon,
                  size: 16,
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(width: 6),
                Text(fuelType.getLocalizedName(currentCountry)),
              ],
            ),
            selected: isSelected,
            onSelected: (_) => onChanged(fuelType),
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            labelStyle: TextStyle(
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.chipRadius),
              side: BorderSide(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
          );
        },
      ),
    );
  }
}
