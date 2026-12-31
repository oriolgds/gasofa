import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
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
import '../providers/user_discounts_provider.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/database_service.dart';
import '../widgets/bouncing_widget.dart';
import '../config/constants.dart';
import '../config/design_tokens.dart';
import '../widgets/app_ui.dart';
import '../services/analytics_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AddDiscountScreen extends StatefulWidget {
  final UserDiscount? existing;

  const AddDiscountScreen({super.key, this.existing});

  @override
  State<AddDiscountScreen> createState() => _AddDiscountScreenState();
}

class _AddDiscountScreenState extends State<AddDiscountScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController(); // Centavos
  final _amountPercentController = TextEditingController(); // Porcentaje
  final _scrollController = ScrollController();

  final List<DiscountRule> _rules = [];
  final List<TextEditingController> _ruleControllers = [];
  String _logicalOperator = 'AND';

  List<String> _selectedStationIds = [];
  bool _pickSpecificStations = false;

  List<BrandEntity> _brands = [];
  CacheStore? _cacheStore;

  int? _colorIndex;
  late List<int> _availableColorIndices;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final e = widget.existing!;
      _colorIndex = e.colorIndex;
      _availableColorIndices = List.generate(
        AppColors.walletGradients.length,
        (index) => index,
      );
      if (_colorIndex != null &&
          _colorIndex! >= 0 &&
          _colorIndex! < AppColors.walletGradients.length) {
        _availableColorIndices.remove(_colorIndex);
      } else {
        _colorIndex = Random().nextInt(AppColors.walletGradients.length);
        _availableColorIndices.remove(_colorIndex);
      }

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

      final visibleRules = e.rules
          .where((r) => r.target != null && !r.target!.startsWith('_'))
          .toList();
      for (var r in visibleRules) {
        _addRule(
          DiscountRule(
            target: r.target,
            value: r.value,
            logicalOperator: r.logicalOperator,
          ),
        );
      }

      if (_rules.isNotEmpty) {
        _logicalOperator = _rules.first.logicalOperator ?? 'AND';
      }
    } else {
      _availableColorIndices = List.generate(
        AppColors.walletGradients.length,
        (index) => index,
      );
      _colorIndex = Random().nextInt(AppColors.walletGradients.length);
      _availableColorIndices.remove(_colorIndex);
      // widget.existing is null, we randomly picked one
    }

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

  void _changeColor() {
    setState(() {
      if (_availableColorIndices.isEmpty) {
        _availableColorIndices = List.generate(
          AppColors.walletGradients.length,
          (index) => index,
        );
        if (_colorIndex != null) {
          _availableColorIndices.remove(_colorIndex);
        }
      }
      if (_availableColorIndices.isNotEmpty) {
        final randomPos = _availableColorIndices.length == 1
            ? 0
            : (DateTime.now().millisecondsSinceEpoch %
                  _availableColorIndices.length);
        _colorIndex = _availableColorIndices[randomPos];
        _availableColorIndices.removeAt(randomPos);
      }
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
    _cacheStore?.close();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    final cents =
        double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;
    final percent =
        double.tryParse(_amountPercentController.text.replaceAll(',', '.')) ??
        0.0;

    if (title.isEmpty) {
      _showError('Por favor, indica un nombre para la tarjeta.');
      return;
    }
    if (cents <= 0 && percent <= 0) {
      _showError('Indica un importe (céntimos o porcentaje).');
      return;
    }

    for (int i = 0; i < _rules.length; i++) {
      _rules[i].value = _ruleControllers[i].text.trim();
    }

    final savedRules = List<DiscountRule>.from(_rules);
    if (percent > 0 && cents > 0) {
      savedRules.add(
        DiscountRule(
          target: '_percent',
          value: percent.toString(),
          logicalOperator: 'AND',
        ),
      );
    }

    final discount = UserDiscount(
      title: title,
      amount: cents > 0 ? cents : percent,
      isPercentage: cents <= 0 && percent > 0,
      rules: savedRules,
      stationIds: _pickSpecificStations ? _selectedStationIds : [],
      colorIndex: _colorIndex,
    );

    final provider = context.read<UserDiscountsProvider>();
    if (_isEditing) {
      discount.id = widget.existing!.id;
      discount.isEnabled = widget.existing!.isEnabled;
      provider.updateDiscount(widget.existing!.id, discount);
    } else {
      provider.addDiscount(discount);
    }
    AnalyticsService.logCardConfigured(isEditing: _isEditing);
    Navigator.pop(context);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
        shape: RoundedRectangleBorder(
          borderRadius: AppDesign.rounded(AppDesign.controlRadius),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final walletGradient = AppColors.walletGradients[_colorIndex ?? 0];

    return AppScreen(
      title: _isEditing ? 'Configurar Tarjeta' : 'Añadir Tarjeta',
      leading: IconButton(
        tooltip: 'Cerrar',
        icon: const Icon(Icons.close_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCardPreview(walletGradient),
                  const SizedBox(height: AppDesign.sectionSpacing),
                  SectionHeader(
                    title: 'Identidad',
                    subtitle: 'Nombre y aspecto de la tarjeta',
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: _buildFloatingInput(
                      controller: _titleController,
                      hint: 'Nombre de la promoción o tarjeta',
                      theme: theme,
                    ),
                  ),
                  const SizedBox(height: AppDesign.sectionSpacing),
                  SectionHeader(
                    title: 'Importe',
                    subtitle: 'Añade céntimos, porcentaje o ambos',
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Column(
                      children: [
                        _buildGiantNumberInput(
                          controller: _amountController,
                          hint: '0',
                          suffix: 'cts',
                          label: 'Céntimos por litro',
                          theme: theme,
                        ),
                        const Divider(height: 24),
                        _buildGiantNumberInput(
                          controller: _amountPercentController,
                          hint: '0',
                          suffix: '%',
                          label: 'Porcentaje',
                          theme: theme,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesign.sectionSpacing),
                  SectionHeader(
                    title: 'Gasolineras elegibles',
                    subtitle: 'Elige criterios o gasolineras específicas',
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('Criterios'),
                          icon: Icon(Icons.rule_rounded),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('Específicas'),
                          icon: Icon(Icons.location_on_outlined),
                        ),
                      ],
                      selected: {_pickSpecificStations},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          setState(
                            () => _pickSpecificStations = selection.first,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedCrossFade(
                    duration: AppDesign.mediumAnimation,
                    crossFadeState: _pickSpecificStations
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: _buildCriteriaArea(theme),
                    secondChild: _buildMapArea(theme),
                  ),
                  const SizedBox(height: AppDesign.sectionSpacing),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.save_rounded : Icons.add_rounded,
                    ),
                    label: Text(
                      _isEditing ? 'Guardar Cambios' : 'Generar Tarjeta',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<UserDiscountsProvider>().removeDiscount(
                          widget.existing!.id,
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Eliminar Tarjeta'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPreview(List<Color> gradient) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          BouncingWidget(
            onTap: _changeColor,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppDesign.rounded(AppDesign.controlRadius),
              ),
              child: const Icon(Icons.style_rounded, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vista previa',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Toca el color para personalizarla',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Cambiar color',
            onPressed: _changeColor,
            icon: const Icon(Icons.palette_outlined),
          ),
        ],
      ),
    );
  }

  // --- Sub-builder elements ---

  Widget _buildFloatingInput({
    required TextEditingController controller,
    required String hint,
    required ThemeData theme,
  }) {
    return TextField(
      controller: controller,
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.local_offer_outlined),
      ),
    );
  }

  Widget _buildGiantNumberInput({
    required TextEditingController controller,
    required String hint,
    required String suffix,
    required String label,
    required ThemeData theme,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*')),
      ],
      style: theme.textTheme.headlineSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        prefixIcon: Icon(
          suffix == '%' ? Icons.percent_rounded : Icons.numbers_rounded,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildCriteriaArea(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_rules.isNotEmpty) ...[
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              initialValue: _logicalOperator,
              decoration: const InputDecoration(labelText: 'Combinar reglas'),
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _logicalOperator = val;
                    for (final rule in _rules) {
                      rule.logicalOperator = val;
                    }
                  });
                }
              },
              items: const [
                DropdownMenuItem(
                  value: 'AND',
                  child: Text('TODAS ESTAS REGLAS (AND)'),
                ),
                DropdownMenuItem(
                  value: 'OR',
                  child: Text('CUALQUIER REGLA (OR)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        ..._rules.asMap().entries.map((entry) {
          final index = entry.key;
          final rule = entry.value;
          final controller = _ruleControllers[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: rule.target,
                          decoration: const InputDecoration(
                            labelText: 'Criterio',
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => rule.target = val);
                            }
                          },
                          items: const [
                            DropdownMenuItem(
                              value: 'brand',
                              child: Text('Marca'),
                            ),
                            DropdownMenuItem(
                              value: 'name',
                              child: Text('Nombre'),
                            ),
                            DropdownMenuItem(
                              value: 'location',
                              child: Text('Lugar'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Eliminar regla',
                        onPressed: () => _removeRule(index),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          foregroundColor: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (rule.target == 'brand')
                    Autocomplete<String>(
                      initialValue: TextEditingValue(text: controller.text),
                      optionsBuilder: (textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return _brands.map((b) => _capitalize(b.brandId));
                        }
                        return _brands
                            .map((b) => _capitalize(b.brandId))
                            .where(
                              (brand) => brand.toLowerCase().contains(
                                textEditingValue.text.toLowerCase(),
                              ),
                            );
                      },
                      onSelected: (selection) {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          controller.text = selection;
                          rule.value = selection;
                          if (_titleController.text.isEmpty) {
                            _titleController.text = selection;
                          }
                        });
                      },
                      optionsViewBuilder: (context, onSelected, options) {
                        return Align(
                          alignment: Alignment.topLeft,
                          child: Material(
                            elevation: 2,
                            borderRadius: AppDesign.rounded(
                              AppDesign.controlRadius,
                            ),
                            color: colorScheme.surfaceContainerHigh,
                            clipBehavior: Clip.antiAlias,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxHeight: 200,
                                maxWidth: 280,
                              ),
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: options.length,
                                itemBuilder: (context, index) {
                                  final option = options.elementAt(index);
                                  final logoUrl = BrandService().getLogoUrl(
                                    option,
                                  );
                                  return ListTile(
                                    onTap: () => onSelected(option),
                                    leading: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: logoUrl != null
                                          ? CachedNetworkImage(
                                              imageUrl: logoUrl,
                                              fit: BoxFit.contain,
                                              errorListener: (_) {},
                                              errorWidget: (_, _, _) => Icon(
                                                Icons.local_gas_station_rounded,
                                                size: 18,
                                                color: colorScheme.onSurface,
                                              ),
                                            )
                                          : Icon(
                                              Icons.local_gas_station_rounded,
                                              size: 18,
                                              color: colorScheme.onSurface,
                                            ),
                                    ),
                                    title: Text(
                                      option,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: colorScheme.onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      },
                      fieldViewBuilder:
                          (
                            context,
                            textEditingController,
                            focusNode,
                            onFieldSubmitted,
                          ) {
                            return TextField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              onChanged: (value) => controller.text = value,
                              onSubmitted: (_) => onFieldSubmitted(),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Elige una marca o escribe...',
                                prefixIcon: Icon(Icons.search_rounded),
                              ),
                            );
                          },
                    )
                  else
                    TextField(
                      controller: controller,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Valor',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _addRule(
                DiscountRule(
                  target: 'brand',
                  value: '',
                  logicalOperator: _logicalOperator,
                ),
              );
            });
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Añadir regla'),
        ),
      ],
    );
  }

  Widget _buildMapArea(ThemeData theme) {
    return _StationMapPicker(
      selectedIds: _selectedStationIds,
      cacheStore: _cacheStore,
      onChanged: (ids) => setState(() => _selectedStationIds = ids),
    );
  }
}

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
  final _mapController = MapController();
  late List<String> _ids;
  Timer? _debounce;
  LatLngBounds? _currentBounds;
  double _currentZoom = 6.0;

  @override
  void initState() {
    super.initState();
    _ids = List.from(widget.selectedIds);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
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

    double cLat = 40.4168, cLng = -3.7038, initialZoom = 6.0;
    if (provider.userPosition != null) {
      cLat = provider.userPosition!.latitude;
      cLng = provider.userPosition!.longitude;
      initialZoom = 12.0;
    }

    if (!cLat.isFinite || !cLng.isFinite) {
      cLat = 40.4168;
      cLng = -3.7038;
      initialZoom = 6.0;
    }

    List stations;
    if (_currentBounds != null) {
      stations = List.from(
        provider.getStationsForMap(bounds: _currentBounds!, zoom: _currentZoom),
      );
    } else {
      if (provider.allFilteredStations.length < 50) {
        stations = List.from(provider.allFilteredStations);
      } else {
        stations = [];
      }
    }

    // Always include selected stations so they are visible even if out of bounds or clustered
    final selectedStations = provider.filteredStations
        .where((s) => _ids.contains(s.id))
        .toList();
    for (var s in selectedStations) {
      if (!stations.any((st) => st.id == s.id)) {
        stations.add(s);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: AppDesign.rounded(AppDesign.cardRadius),
            child: SizedBox(
              height: 380,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: LatLng(cLat, cLng),
                  initialZoom: initialZoom,
                  maxZoom: 18.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                  onMapReady: () {
                    if (mounted) {
                      setState(() {
                        _currentBounds = _mapController.camera.visibleBounds;
                        _currentZoom = _mapController.camera.zoom;
                      });
                    }
                  },
                  onPositionChanged: (position, hasGesture) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 200), () {
                      if (mounted) {
                        setState(() {
                          _currentBounds = position.visibleBounds;
                          _currentZoom = position.zoom;
                        });
                      }
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: () {
                      final cartoKey = dotenv.env['CARTO'] ?? '';
                      final keyParam = cartoKey.isNotEmpty
                          ? '?key=$cartoKey'
                          : '';
                      return 'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png$keyParam';
                    }(),
                    userAgentPackageName: 'com.gasofa.app',
                    retinaMode: RetinaMode.isHighDensity(context),
                    tileProvider: widget.cacheStore != null
                        ? CachedTileProvider(store: widget.cacheStore!)
                        : null,
                  ),
                  MarkerLayer(
                    markers: stations
                        .where(
                          (station) =>
                              station.latitude.isFinite &&
                              station.longitude.isFinite,
                        )
                        .map((station) {
                          final isSelected = _ids.contains(station.id);
                          final logoUrl = BrandService().getLogoUrl(
                            station.name,
                            countryCode: station.country.code,
                          );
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
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: theme.colorScheme.onSurface,
                                    width: 2,
                                  ),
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
                                          errorListener: (_) {},
                                          errorWidget: (_, _, _) => Icon(
                                            Icons.local_gas_station_rounded,
                                            size: 18,
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        )
                                      : Icon(
                                          Icons.local_gas_station_rounded,
                                          size: 18,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_ids.isNotEmpty) ...[
          const SizedBox(height: 24),
          ...selectedStations.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Quitar gasolinera',
                      onPressed: () => _toggle(s.id),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
