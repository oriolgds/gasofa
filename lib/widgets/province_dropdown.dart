/// Province dropdown selector widget
library;

import 'package:material_ui/material_ui.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';
import 'package:easy_localization/easy_localization.dart';

class ProvinceDropdown extends StatelessWidget {
  final String? selectedProvinceCode;
  final ValueChanged<String?> onChanged;
  final bool useLocation;
  final VoidCallback onUseLocationTap;

  const ProvinceDropdown({
    super.key,
    required this.selectedProvinceCode,
    required this.onChanged,
    required this.useLocation,
    required this.onUseLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Convert map to sorted list
    final sortedProvinces = provincesCodes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Use location toggle
        InkWell(
          onTap: onUseLocationTap,
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: useLocation
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerLow,
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              border: Border.all(
                color: useLocation
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.my_location,
                  color: useLocation
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Usar mi ubicación',
                    style: TextStyle(
                      color: useLocation
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
                      fontWeight: useLocation
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (useLocation)
                  Icon(Icons.check_circle, color: theme.colorScheme.primary),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Province dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: Text('select_province'.tr()),
              value: selectedProvinceCode,
              onChanged: onChanged,
              items: sortedProvinces.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
