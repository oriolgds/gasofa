/// Full-page Add / Edit Discount screen with brand selector, animated steps,
/// and an inline map for picking specific gas stations.
library;

import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_file_store/dio_cache_interceptor_file_store.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:provider/provider.dart';
import '../models/user_discount.dart';
import '../models/brand_entity.dart';
import '../models/gas_station.dart';
import '../providers/user_discounts_provider.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/database_service.dart';
import '../widgets/bouncing_widget.dart';

// ────────────────────────────────────────────────────────────────────────────

class AddDiscountScreen extends StatefulWidget {
  /// When non-null, the screen is in edit mode.
  final UserDiscount? existing;

  const AddDiscountScreen({super.key, this.existing});

  @override
  State<AddDiscountScreen> createState() => _AddDiscountScreenState();
}

class _AddDiscountScreenState extends State<AddDiscountScreen>
    with TickerProviderStateMixin {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _scrollController = ScrollController();

  // ── Animation ──────────────────────────────────────────────────────────────
  late AnimationController _headerController;
  late Animation<double> _headerFade;

  // ── State ──────────────────────────────────────────────────────────────────
  bool _isPercentage = false;
  BrandEntity? _selectedBrand; // null = custom / no brand
  List<String> _selectedStationIds = [];
  bool _pickSpecificStations = false;

  // Brands from BrandService
  List<BrandEntity> _brands = [];
  bool _brandsLoading = true;

  // Map
  CacheStore? _cacheStore;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );

    if (_isEditing) {
      final e = widget.existing!;
      _titleController.text = e.title;
      _amountController.text = e.amount.toString();
      _isPercentage = e.isPercentage;
      _selectedStationIds = List.from(e.stationIds);
      _pickSpecificStations = e.stationIds.isNotEmpty;
    }

    _headerController.forward();
    _loadBrands();

    getTemporaryDirectory().then((dir) {
      if (mounted) {
        setState(() {
          _cacheStore = FileCacheStore(
            '${dir.path}${Platform.pathSeparator}MapTiles',
          );
        });
      }
    });
  }

  Future<void> _loadBrands() async {
    final db = DatabaseService();
    final brands = await db.getAllBrands();
    if (mounted) {
      setState(() {
        _brands = brands;
        _brandsLoading = false;

        // Restore brand selection in edit mode
        if (_isEditing && widget.existing!.brandId != null) {
          _selectedBrand = brands
              .where((b) => b.brandId == widget.existing!.brandId)
              .firstOrNull;
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _scrollController.dispose();
    _headerController.dispose();
    _cacheStore?.close();
    super.dispose();
  }

  // ── Save ───────────────────────────────────────────────────────────────────
  void _save() {
    final title = _titleController.text.trim();
    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;

    if (title.isEmpty) {
      _showError('Introduce un nombre para el descuento');
      return;
    }
    if (amount <= 0) {
      _showError('El importe debe ser mayor que 0');
      return;
    }

    final rules = _selectedBrand != null
        ? [
            DiscountRule(
              target: 'brand',
              // Use the first keyword of the brand for matching
              value: _selectedBrand!.keywords.isNotEmpty
                  ? _selectedBrand!.keywords.first.toLowerCase()
                  : _selectedBrand!.brandId.toLowerCase(),
              logicalOperator: 'OR',
            ),
          ]
        : <DiscountRule>[];

    final discount = UserDiscount(
      title: title,
      amount: amount,
      isPercentage: _isPercentage,
      rules: rules,
      stationIds: _pickSpecificStations ? _selectedStationIds : [],
      brandId: _selectedBrand?.brandId,
    );

    final provider = context.read<UserDiscountsProvider>();
    if (_isEditing) {
      discount.id = widget.existing!.id;
      provider.updateDiscount(widget.existing!.id, discount);
    } else {
      provider.addDiscount(discount);
    }

    Navigator.pop(context);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      ),
    );
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          _buildAppBar(theme),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                _buildBrandSection(theme),
                const SizedBox(height: 28),
                _buildDetailsSection(theme),
                const SizedBox(height: 28),
                _buildStationScopeSection(theme),
                const SizedBox(height: 36),
                _buildSaveButton(theme),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── App bar ────────────────────────────────────────────────────────────────
  Widget _buildAppBar(ThemeData theme) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 130,
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: BouncingWidget(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(12),
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back_rounded,
            color: theme.colorScheme.onSurface,
            size: 22,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: FadeTransition(
          opacity: _headerFade,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Editar descuento' : 'Nuevo descuento',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _isEditing
                    ? 'Modifica los detalles de tu descuento'
                    : 'Configura tu descuento personalizado',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primaryContainer.withAlpha(60),
                theme.colorScheme.secondaryContainer.withAlpha(30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Brand Selector ─────────────────────────────────────────────────────────
  Widget _buildBrandSection(ThemeData theme) {
    return _Section(
      icon: Icons.local_gas_station_rounded,
      iconColor: const Color(0xFF1976D2),
      title: 'Marca de gasolinera',
      subtitle: 'Selecciona la cadena a la que aplica el descuento',
      child: SizedBox(
        height: 96,
        child: _brandsLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: _brands.length + 1, // +1 for "Todas"
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // "Todas las marcas" chip
                    final isSelected = _selectedBrand == null;
                    return _BrandChip(
                      label: 'Todas',
                      logoUrl: null,
                      isSelected: isSelected,
                      onTap: () => setState(() => _selectedBrand = null),
                    );
                  }
                  final brand = _brands[index - 1];
                  final isSelected = _selectedBrand?.brandId == brand.brandId;
                  return _BrandChip(
                    label: brand.brandId,
                    logoUrl: brand.logoUrl,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedBrand = isSelected ? null : brand;
                        // Auto-fill title if empty
                        if (!isSelected && _titleController.text.isEmpty) {
                          _titleController.text = brand.brandId;
                        }
                      });
                    },
                  );
                },
              ),
      ),
    );
  }

  // ── Discount Details ───────────────────────────────────────────────────────
  Widget _buildDetailsSection(ThemeData theme) {
    return _Section(
      icon: Icons.percent_rounded,
      iconColor: const Color(0xFF388E3C),
      title: 'Importe del descuento',
      subtitle: 'Indica cuánto descuento aplica',
      child: Column(
        children: [
          // Name field
          _StyledTextField(
            controller: _titleController,
            label: 'Nombre (ej. Repsol Waylet)',
            icon: Icons.label_outline_rounded,
          ),
          const SizedBox(height: 16),

          // Amount + type row
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _StyledTextField(
                  controller: _amountController,
                  label: 'Importe',
                  icon: Icons.euro_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*[,.]?\d*'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _TypeToggle(
                  isPercentage: _isPercentage,
                  onChanged: (v) => setState(() => _isPercentage = v),
                ),
              ),
            ],
          ),

          // Preview pill
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: _amountController.text.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _DiscountPreview(
                      amount:
                          double.tryParse(
                            _amountController.text.replaceAll(',', '.'),
                          ) ??
                          0,
                      isPercentage: _isPercentage,
                      brandName: _selectedBrand?.brandId,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // ── Station Scope ──────────────────────────────────────────────────────────
  Widget _buildStationScopeSection(ThemeData theme) {
    return _Section(
      icon: Icons.map_rounded,
      iconColor: const Color(0xFF7B1FA2),
      title: 'Gasolineras',
      subtitle: 'Elige si el descuento aplica a todas o a unas específicas',
      child: Column(
        children: [
          // Toggle
          Row(
            children: [
              Expanded(
                child: _ScopeToggleCard(
                  icon: Icons.public_rounded,
                  label: 'Todas las gasolineras',
                  isSelected: !_pickSpecificStations,
                  onTap: () => setState(() {
                    _pickSpecificStations = false;
                    _selectedStationIds.clear();
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScopeToggleCard(
                  icon: Icons.pin_drop_rounded,
                  label: 'Gasolineras específicas',
                  isSelected: _pickSpecificStations,
                  onTap: () =>
                      setState(() => _pickSpecificStations = true),
                ),
              ),
            ],
          ),

          // Map picker (animated reveal)
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            child: _pickSpecificStations
                ? Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: _StationMapPicker(
                      selectedIds: _selectedStationIds,
                      cacheStore: _cacheStore,
                      onChanged: (ids) =>
                          setState(() => _selectedStationIds = ids),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // ── Save Button ────────────────────────────────────────────────────────────
  Widget _buildSaveButton(ThemeData theme) {
    return BouncingWidget(
      onTap: _save,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1565C0).withAlpha(80),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isEditing ? Icons.check_rounded : Icons.add_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              _isEditing ? 'Guardar cambios' : 'Crear descuento',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Sub-widgets
// ════════════════════════════════════════════════════════════════════════════

/// Labeled section with icon header.
class _Section extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget child;

  const _Section({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(theme.brightness == Brightness.dark ? 20 : 6),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }
}

/// Brand chip with logo and selection state.
class _BrandChip extends StatelessWidget {
  final String label;
  final String? logoUrl;
  final bool isSelected;
  final VoidCallback onTap;

  const _BrandChip({
    required this.label,
    required this.logoUrl,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BouncingWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 76,
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withAlpha(100),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withAlpha(40),
                    blurRadius: 8,
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (logoUrl != null)
              SizedBox(
                width: 40,
                height: 40,
                child: CachedNetworkImage(
                  imageUrl: logoUrl!,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => Icon(
                    Icons.local_gas_station_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 28,
                  ),
                ),
              )
            else
              Icon(
                Icons.all_inclusive_rounded,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 28,
              ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Styled text input.
class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _StyledTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: TextStyle(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18, color: theme.colorScheme.primary),
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outlineVariant.withAlpha(80),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}

/// Toggle between cents/L and percentage.
class _TypeToggle extends StatelessWidget {
  final bool isPercentage;
  final ValueChanged<bool> onChanged;

  const _TypeToggle({required this.isPercentage, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withAlpha(80),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withAlpha(80),
        ),
      ),
      child: Column(
        children: [
          _ToggleOption(
            label: 'Cts/L',
            isSelected: !isPercentage,
            onTap: () => onChanged(false),
            roundTop: true,
          ),
          Container(
            height: 1,
            color: theme.colorScheme.outlineVariant.withAlpha(60),
          ),
          _ToggleOption(
            label: '%',
            isSelected: isPercentage,
            onTap: () => onChanged(true),
            roundTop: false,
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool roundTop;

  const _ToggleOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.roundTop,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.vertical(
            top: roundTop ? const Radius.circular(11) : Radius.zero,
            bottom: roundTop ? Radius.zero : const Radius.circular(11),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

/// Preview pill showing what the discount looks like.
class _DiscountPreview extends StatelessWidget {
  final double amount;
  final bool isPercentage;
  final String? brandName;

  const _DiscountPreview({
    required this.amount,
    required this.isPercentage,
    this.brandName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountStr = isPercentage
        ? '${amount.toStringAsFixed(1)}%'
        : '${amount.toStringAsFixed(0)} cts/L';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_offer_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            brandName != null
                ? 'Descuento de $amountStr en $brandName'
                : 'Descuento de $amountStr',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card for "all" vs "specific" toggle.
class _ScopeToggleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ScopeToggleCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BouncingWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest.withAlpha(60),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant.withAlpha(80),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurfaceVariant,
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Station Map Picker
// ════════════════════════════════════════════════════════════════════════════

class _StationMapPicker extends StatefulWidget {
  final List<String> selectedIds;
  final CacheStore? cacheStore;
  final ValueChanged<List<String>> onChanged;

  const _StationMapPicker({
    required this.selectedIds,
    required this.cacheStore,
    required this.onChanged,
  });

  @override
  State<_StationMapPicker> createState() => _StationMapPickerState();
}

class _StationMapPickerState extends State<_StationMapPicker> {
  final MapController _mapController = MapController();
  late List<String> _ids;

  @override
  void initState() {
    super.initState();
    _ids = List.from(widget.selectedIds);
  }

  void _toggle(String id) {
    setState(() {
      if (_ids.contains(id)) {
        _ids.remove(id);
      } else {
        _ids.add(id);
      }
    });
    widget.onChanged(_ids);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<GasStationsProvider>();
    final stations = provider.filteredStations;

    // Center on Spain by default
    double cLat = 40.4168, cLng = -3.7038;
    double zoom = 6.0;
    if (provider.userPosition != null) {
      cLat = provider.userPosition!.latitude;
      cLng = provider.userPosition!.longitude;
      zoom = 12.0;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Counter badge
        if (_ids.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.pin_drop_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_ids.length} gasolinera${_ids.length == 1 ? '' : 's'} seleccionada${_ids.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Map
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 320,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(cLat, cLng),
                initialZoom: zoom,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.gasofa.app',
                  tileProvider: widget.cacheStore != null
                      ? CachedTileProvider(store: widget.cacheStore!)
                      : null,
                ),
                MarkerLayer(
                  markers: stations.map((station) {
                    final isSelected = _ids.contains(station.id);
                    return Marker(
                      point: LatLng(station.latitude, station.longitude),
                      width: 36,
                      height: 36,
                      child: GestureDetector(
                        onTap: () => _toggle(station.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.primary,
                              width: isSelected ? 0 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary
                                    .withAlpha(isSelected ? 100 : 40),
                                blurRadius: isSelected ? 10 : 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.local_gas_station_rounded,
                            size: 18,
                            color: isSelected
                                ? Colors.white
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),
        Text(
          'Toca las gasolineras para seleccionarlas',
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),

        // Selected station list
        if (_ids.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...stations
              .where((s) => _ids.contains(s.id))
              .map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _SelectedStationRow(
                    station: s,
                    onRemove: () => _toggle(s.id),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}

class _SelectedStationRow extends StatelessWidget {
  final GasStation station;
  final VoidCallback onRemove;

  const _SelectedStationRow({required this.station, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoUrl = BrandService().getLogoUrl(station.name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withAlpha(80),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          if (logoUrl != null)
            SizedBox(
              width: 24,
              height: 24,
              child: CachedNetworkImage(
                imageUrl: logoUrl,
                fit: BoxFit.contain,
                errorWidget: (_, _, _) => Icon(
                  Icons.local_gas_station_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
            )
          else
            Icon(
              Icons.local_gas_station_rounded,
              size: 18,
              color: theme.colorScheme.primary,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  station.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  station.locality,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          BouncingWidget(
            onTap: onRemove,
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
