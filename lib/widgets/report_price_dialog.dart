/// Bottom sheet modal to allow users to report an incorrect fuel price.
library;

import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/community_price_entity.dart';
import '../services/community_price_service.dart';
import '../config/design_tokens.dart';

class ReportPriceDialog extends StatefulWidget {
  final GasStation station;

  const ReportPriceDialog({super.key, required this.station});

  static Future<CommunityPriceEntity?> show(
    BuildContext context,
    GasStation station,
  ) {
    return showModalBottomSheet<CommunityPriceEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ReportPriceDialog(station: station),
    );
  }

  @override
  State<ReportPriceDialog> createState() => _ReportPriceDialogState();
}

class _ReportPriceDialogState extends State<ReportPriceDialog> {
  late FuelType _selectedFuelType;
  final TextEditingController _priceController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Default to first available fuel type or gasolina95
    final available = FuelType.values
        .where((f) => widget.station.hasPrice(f))
        .toList();
    _selectedFuelType = available.isNotEmpty
        ? available.first
        : FuelType.gasolina95;
    _updateDefaultPrice();
  }

  void _updateDefaultPrice() {
    final price = widget.station.getPrice(_selectedFuelType);
    if (price != null) {
      _priceController.text = price.toStringAsFixed(3);
    } else {
      _priceController.text = '';
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    final text = _priceController.text.replaceAll(',', '.').trim();
    final price = double.tryParse(text);

    if (price == null || price <= 0 || price > 5.0) {
      setState(() {
        _errorMessage = 'Por favor, introduce un precio válido (ej: 1.459)';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final entity = await CommunityPriceService().reportPrice(
        stationId: widget.station.id,
        country: widget.station.country,
        fuelType: _selectedFuelType,
        price: price,
      );

      if (mounted) {
        Navigator.pop(context, entity);
      }
    } on CommunityPriceException catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        final msgKey = switch (e.type) {
          CommunityPriceErrorType.dailyLimitExceeded =>
            'community_error_daily_limit',
          CommunityPriceErrorType.alreadyVoted =>
            'community_error_already_voted',
          CommunityPriceErrorType.generic => 'community_error_generic',
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msgKey.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.onError),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'community_error_generic'.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.onError),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: AppDesign.cardPadding,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.vertical(
            top: AppDesign.radius(AppDesign.cardRadius),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.report_problem_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reportar precio incorrecto',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          widget.station.name,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Fuel Type Selector
              Text(
                'Selecciona el combustible',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<FuelType>(
                initialValue: _selectedFuelType,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest
                      .withAlpha(120),
                  border: OutlineInputBorder(
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: FuelType.values.map((fuel) {
                  return DropdownMenuItem<FuelType>(
                    value: fuel,
                    child: Text(fuel.getLocalizedName(widget.station.country)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedFuelType = val;
                      _updateDefaultPrice();
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Price input
              Text(
                'Precio real por litro (${widget.station.country.priceUnit})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'Ej. 1.459',
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest
                      .withAlpha(120),
                  suffixText: widget.station.country.priceUnit,
                  errorText: _errorMessage,
                  border: OutlineInputBorder(
                    borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Community note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withAlpha(60),
                  borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                  border: Border.all(
                    color: theme.colorScheme.primary.withAlpha(60),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tu precio se publicará para la comunidad. Si recibe 3 me gusta se mostrará como el precio oficial. Expira a los 5 días.',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submitReport,
                  icon: _isSubmitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isSubmitting ? 'Enviando...' : 'Publicar reporte',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
