/// Full-page Add / Edit Discount screen with rule builder, animated steps,
/// and an inline map with brand icons for picking specific gas stations.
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
import '../config/constants.dart';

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
  final _amountController = TextEditingController(); // Centavos
  final _amountPercentController = TextEditingController(); // Porcentaje
  final _scrollController = ScrollController();

  // ── Rules ──────────────────────────────────────────────────────────────────
  final List<DiscountRule> _rules = [];
  final List<TextEditingController> _ruleControllers = [];
  String _logicalOperator = 'AND';

  // ── Animation ──────────────────────────────────────────────────────────────
  late AnimationController _headerController;
  late Animation<double> _headerFade;

  // ── State ──────────────────────────────────────────────────────────────────
  List<String> _selectedStationIds = [];
  bool _pickSpecificStations = false;

  // Brands for modal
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

      double c = 0.0;
      double p = 0.0;
      
      if (e.isPercentage) {
        p = e.amount;
      } else {
        c = e.amount;
      }

      for (var r in e.rules) {
        if (r.target == '_percent') {
          p += double.tryParse(r.value ?? '') ?? 0.0;
        } else if (r.target == '_cents') {
          c += double.tryParse(r.value ?? '') ?? 0.0;
        }
      }

      if (c > 0) _amountController.text = c.toString();
      if (p > 0) _amountPercentController.text = p.toString();

      _selectedStationIds = List.from(e.stationIds);
      _pickSpecificStations = e.stationIds.isNotEmpty;

      final visibleRules = e.rules.where((r) => r.target != null && !r.target!.startsWith('_')).toList();
      for (var r in visibleRules) {
        _addRule(DiscountRule(target: r.target, value: r.value, logicalOperator: r.logicalOperator));
      }

      if (_rules.isNotEmpty) {
        _logicalOperator = _rules.first.logicalOperator ?? 'AND';
      }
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
      });
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  void _addRule(DiscountRule rule) {
    _rules.add(rule);
    _ruleControllers.add(TextEditingController(text: rule.value));
  }

  void _removeRule(int index) {
    setState(() {
      _rules.removeAt(index);
      _ruleControllers[index].dispose();
      _ruleControllers.removeAt(index);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _amountPercentController.dispose();
    for (var c in _ruleControllers) {
      c.dispose();
    }
    _scrollController.dispose();
    _headerController.dispose();
    _cacheStore?.close();
    super.dispose();
  }

  // ── Save ───────────────────────────────────────────────────────────────────
  void _save() {
    final title = _titleController.text.trim();
    final cents =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;
    final percent =
        double.tryParse(_amountPercentController.text.replaceAll(',', '.')) ?? 0.0;

    if (title.isEmpty) {
      _showError('Introduce un nombre para el descuento');
      return;
    }
    if (cents <= 0 && percent <= 0) {
      _showError('Debe introducir un descuento (céntimos o porcentaje)');
      return;
    }

    // Capture text controller values into rules
    for (int i = 0; i < _rules.length; i++) {
      _rules[i].value = _ruleControllers[i].text.trim();
    }

    final savedRules = List<DiscountRule>.from(_rules);
    if (percent > 0 && cents > 0) {
      // Both exist: we set cents as base, and add a hidden rule for percent
      savedRules.add(DiscountRule(target: '_percent', value: percent.toString(), logicalOperator: 'AND'));
    }

    final discount = UserDiscount(
      title: title,
      amount: cents > 0 ? cents : percent,
      isPercentage: cents <= 0 && percent > 0,
      rules: savedRules,
      stationIds: _pickSpecificStations ? _selectedStationIds : [],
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
                const SizedBox(height: 12),
                _buildDetailsSection(theme),
                const SizedBox(height: 24),
                _buildCriteriaSection(theme),
                const SizedBox(height: 24),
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
                    : 'Configura un descuento a tu medida',
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Discount Details ───────────────────────────────────────────────────────
  Widget _buildDetailsSection(ThemeData theme) {
    return _Section(
      icon: Icons.percent_rounded,
      iconColor: AppColors.primary,
      title: 'Importe del descuento',
      subtitle: 'Configura descuento en céntimos, porcentaje o ambos',
      child: Column(
        children: [
          // Name field
          _StyledTextField(
            controller: _titleController,
            label: 'Nombre de la promoción (ej. Waylet, Bono...)',
            icon: Icons.label_outline_rounded,
          ),
          const SizedBox(height: 16),

          // Two Amount rows
          Row(
            children: [
              Expanded(
                child: _StyledTextField(
                  controller: _amountController,
                  label: 'Céntimos/Litro',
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
                child: _StyledTextField(
                  controller: _amountPercentController,
                  label: 'Porcentaje (%)',
                  icon: Icons.percent_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*[,.]?\d*'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Rules (Criteria) ───────────────────────────────────────────────────────
  Widget _buildCriteriaSection(ThemeData theme) {
    return _Section(
      icon: Icons.filter_alt_rounded,
      iconColor: AppColors.secondary,
      title: 'Criterios de gasolineras',
      subtitle: 'Elige a qué gasolineras se debe aplicar automáticamente',
      child: Column(
        children: [
          if (_rules.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Operador lógico:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                DropdownButton<String>(
                  value: _logicalOperator,
                  underline: const SizedBox(),
                  icon: Icon(Icons.keyboard_arrow_down, color: AppColors.secondary, size: 20),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _logicalOperator = val;
                        for (var r in _rules) {
                          r.logicalOperator = val;
                        }
                      });
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: 'AND', child: Text('Cumplir TODAS (AND)', style: TextStyle(fontSize: 13))),
                    DropdownMenuItem(value: 'OR', child: Text('Cumplir CUALQUIERA (OR)', style: TextStyle(fontSize: 13))),
                  ],
                ),
              ],
            ),
          const SizedBox(height: 8),

          ..._rules.asMap().entries.map((e) {
            final i = e.key;
            final rule = e.value;
            final cont = _ruleControllers[i];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: rule.target,
                          icon: Icon(Icons.arrow_drop_down, color: AppColors.secondary),
                          onChanged: (val) {
                            if (val != null) setState(() => rule.target = val);
                          },
                          items: const [
                            DropdownMenuItem(value: 'brand', child: Text('Marca', style: TextStyle(fontSize: 12))),
                            DropdownMenuItem(value: 'name', child: Text('Nombre', style: TextStyle(fontSize: 12))),
                            DropdownMenuItem(value: 'location', child: Text('Localidad', style: TextStyle(fontSize: 12))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 5,
                    child: rule.target == 'brand'
                        ? BouncingWidget(
                            onTap: () => _showBrandPickerModal(i, theme),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  if (cont.text.isNotEmpty) ...[
                                    // Try to find the logo
                                    Builder(
                                      builder: (ctx) {
                                        final logoUrl = BrandService().getLogoUrl(cont.text);
                                        if (logoUrl != null) {
                                          return Padding(
                                            padding: const EdgeInsets.only(right: 8.0),
                                            child: SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CachedNetworkImage(
                                                imageUrl: logoUrl,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        _capitalize(cont.text),
                                        style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ] else ...[
                                    Expanded(
                                      child: Text(
                                        'Toca para elegir...',
                                        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                  Icon(Icons.unfold_more_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
                                ],
                              ),
                            ),
                          )
                        : TextField(
                            controller: cont,
                            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Valor',
                              hintStyle: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              filled: true,
                              fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 4),
                  BouncingWidget(
                    onTap: () => _removeRule(i),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(Icons.remove_circle_outline, color: theme.colorScheme.error, size: 20),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          
          Center(
            child: BouncingWidget(
              onTap: () {
                setState(() {
                  _addRule(DiscountRule(target: 'brand', value: '', logicalOperator: _logicalOperator));
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: AppColors.secondary),
                    const SizedBox(width: 6),
                    Text('Añadir Criterio', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBrandPickerModal(int ruleIndex, ThemeData theme) {
    if (_brandsLoading) return; // Optional: show loading indicator
    
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selecciona una marca',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.0,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _brands.length,
                  itemBuilder: (context, index) {
                    final brand = _brands[index];
                    return BouncingWidget(
                      onTap: () {
                        // Apply selected brand ID (e.g. rep, cep...)
                        // Using the first keyword if available, since that matches best
                        // Or just the brandId itself
                        String value = brand.keywords.isNotEmpty
                            ? brand.keywords.first.toLowerCase()
                            : brand.brandId.toLowerCase();
                        
                        setState(() {
                          _ruleControllers[ruleIndex].text = value;
                          // If discount name is empty, auto-fill it to be nice
                          if (_titleController.text.isEmpty) {
                            _titleController.text = _capitalize(brand.brandId);
                          }
                        });
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant.withAlpha(80),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(theme.brightness == Brightness.dark ? 20 : 5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (brand.logoUrl != null)
                              SizedBox(
                                width: 44,
                                height: 44,
                                child: CachedNetworkImage(
                                  imageUrl: brand.logoUrl!,
                                  fit: BoxFit.contain,
                                  errorWidget: (_, __, ___) => Icon(
                                    Icons.local_gas_station_rounded,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    size: 32,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                Icons.all_inclusive_rounded,
                                color: theme.colorScheme.onSurfaceVariant,
                                size: 32,
                              ),
                            const SizedBox(height: 8),
                            Text(
                              _capitalize(brand.brandId),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Station Scope ──────────────────────────────────────────────────────────
  Widget _buildStationScopeSection(ThemeData theme) {
    return _Section(
      icon: Icons.map_rounded,
      iconColor: AppColors.primary,
      title: 'Gasolineras específicas',
      subtitle: 'Si eliges específicas, las reglas de arriba se ignoran',
      child: Column(
        children: [
          // Toggle
          Row(
            children: [
              Expanded(
                child: _ScopeToggleCard(
                  icon: Icons.public_rounded,
                  label: 'Según criterios',
                  isSelected: !_pickSpecificStations,
                  onTap: () => setState(() {
                    _pickSpecificStations = false;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScopeToggleCard(
                  icon: Icons.pin_drop_rounded,
                  label: 'Específicas',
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
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(60),
              blurRadius: 16,
              offset: const Offset(0, 6),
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
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: iconColor.withAlpha(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(theme.brightness == Brightness.dark ? 20 : 4),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ],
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
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
        prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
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
          borderSide: const BorderSide(
            color: AppColors.primary,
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
              ? AppColors.primary.withAlpha(20)
              : theme.colorScheme.surfaceContainerHighest.withAlpha(60),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : theme.colorScheme.outlineVariant.withAlpha(80),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected
                    ? AppColors.primary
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
        if (_ids.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.pin_drop_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_ids.length} gasolinera${_ids.length == 1 ? '' : 's'} seleccionada${_ids.length == 1 ? '' : 's'}',
                    style: TextStyle(
                      color: AppColors.primary,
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
            height: 340,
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
                    final logoUrl = BrandService().getLogoUrl(station.name);
                    
                    return Marker(
                      point: LatLng(station.latitude, station.longitude),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => _toggle(station.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.all(isSelected ? 3 : 5),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: isSelected ? 0 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary
                                    .withAlpha(isSelected ? 100 : 40),
                                blurRadius: isSelected ? 8 : 4,
                              ),
                            ],
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle, 
                              color: Colors.white,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: logoUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: logoUrl,
                                    fit: BoxFit.contain,
                                    errorWidget: (_, _, _) => Icon(
                                      Icons.local_gas_station_rounded,
                                      size: 18,
                                      color: isSelected ? Colors.white : AppColors.primary,
                                    ),
                                  )
                                : Icon(
                                    Icons.local_gas_station_rounded,
                                    size: 18,
                                    color: isSelected ? Colors.white : AppColors.primary,
                                  ),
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
          'Toca las gasolineras para seleccionarlas / desmarcarlas',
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
        color: AppColors.primary.withAlpha(15),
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
                errorWidget: (_, _, _) => const Icon(
                  Icons.local_gas_station_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            )
          else
            const Icon(
              Icons.local_gas_station_rounded,
              size: 18,
              color: AppColors.primary,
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
              size: 20,
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
