import 'dart:async';
import 'dart:io';
import 'dart:math';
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
import 'package:easy_localization/easy_localization.dart';
import '../models/country.dart';
import '../models/user_discount.dart';
import '../models/brand_entity.dart';
import '../providers/user_discounts_provider.dart';
import '../providers/gas_stations_provider.dart';
import '../services/brand_service.dart';
import '../services/database_service.dart';
import '../widgets/bouncing_widget.dart';
import '../config/constants.dart';
import '../services/analytics_service.dart';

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.close_rounded,
            color: theme.colorScheme.onSurface,
            size: 28,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _isEditing
                              ? 'Configurar\nTarjeta'
                              : 'Añadir\nTarjeta',
                          style: TextStyle(
                            fontSize: 42,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      BouncingWidget(
                        onTap: _changeColor,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors:
                                  AppColors.walletGradients[_colorIndex ?? 0],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // NAME INPUT
                  _buildFloatingInput(
                    controller: _titleController,
                    hint: 'Nombre de la promoción o tarjeta',
                    theme: theme,
                  ),
                  const SizedBox(height: 32),

                  // AMOUNTS
                  Text(
                    'IMPORTE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGiantNumberInput(
                          controller: _amountController,
                          hint: '0',
                          suffix: ' cts',
                          theme: theme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 2,
                        height: 40,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.1,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildGiantNumberInput(
                          controller: _amountPercentController,
                          hint: '0',
                          suffix: ' %',
                          theme: theme,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // SCOPE
                  Text(
                    'GASOLINERAS ELEGIBLES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.05,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            title: 'Criterios',
                            isSelected: !_pickSpecificStations,
                            onTap: () =>
                                setState(() => _pickSpecificStations = false),
                          ),
                        ),
                        Expanded(
                          child: _SegmentButton(
                            title: 'Específicas',
                            isSelected: _pickSpecificStations,
                            onTap: () =>
                                setState(() => _pickSpecificStations = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: _pickSpecificStations
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: _buildCriteriaArea(theme),
                    secondChild: _buildMapArea(theme),
                  ),

                  const SizedBox(height: 48),

                  // SAVE BUTTON
                  BouncingWidget(
                    onTap: _save,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          _isEditing ? 'Guardar Cambios' : 'Generar Tarjeta',
                          style: TextStyle(
                            color: theme.colorScheme.surface,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (_isEditing) ...[
                    const SizedBox(height: 16),
                    BouncingWidget(
                      onTap: () {
                        context.read<UserDiscountsProvider>().removeDiscount(
                          widget.existing!.id,
                        );
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.colorScheme.error.withValues(
                              alpha: 0.5,
                            ),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Eliminar Tarjeta',
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 60),
                ],
              ),
            ),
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
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
        ),
        border: UnderlineInputBorder(
          borderSide: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: theme.colorScheme.onSurface, width: 3),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildGiantNumberInput({
    required TextEditingController controller,
    required String hint,
    required String suffix,
    required ThemeData theme,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*[,.]?\d*')),
            ],
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
              letterSpacing: -2.0,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        Text(
          suffix,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildCriteriaArea(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_rules.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: _logicalOperator,
                  underline: const SizedBox(),
                  icon: Icon(
                    Icons.unfold_more_rounded,
                    color: theme.colorScheme.onSurface,
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                  ),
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
              ],
            ),
          ),
        ..._rules.asMap().entries.map((e) {
          final i = e.key;
          final rule = e.value;
          final cont = _ruleControllers[i];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: rule.target,
                    icon: const SizedBox.shrink(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                    onChanged: (val) {
                      if (val != null) setState(() => rule.target = val);
                    },
                    items: [
                      DropdownMenuItem(
                        value: 'brand',
                        child: Text('rule_brand'.tr()),
                      ),
                      DropdownMenuItem(
                        value: 'name',
                        child: Text('rule_name'.tr()),
                      ),
                      DropdownMenuItem(
                        value: 'location',
                        child: Text('rule_location'.tr()),
                      ),
                      DropdownMenuItem(
                        value: 'country',
                        child: Text('rule_country'.tr()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: rule.target == 'brand'
                      ? Autocomplete<String>(
                          initialValue: TextEditingValue(text: cont.text),
                          optionsBuilder: (TextEditingValue textEditingValue) {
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
                          onSelected: (String selection) {
                            FocusScope.of(context).unfocus();
                            setState(() {
                              cont.text = selection;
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
                                elevation: 4.0,
                                borderRadius: BorderRadius.circular(12),
                                color: theme.colorScheme.surface,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxHeight: 200,
                                    maxWidth: 250,
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (BuildContext context, int index) {
                                      final String option = options.elementAt(
                                        index,
                                      );
                                      final logoUrl = BrandService().getLogoUrl(
                                        option,
                                      );
                                      return InkWell(
                                        onTap: () {
                                          onSelected(option);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white,
                                                ),
                                                clipBehavior: Clip.antiAlias,
                                                child: logoUrl != null
                                                    ? CachedNetworkImage(
                                                        imageUrl: logoUrl,
                                                        fit: BoxFit.contain,
                                                      )
                                                    : Icon(
                                                        Icons
                                                            .local_gas_station_rounded,
                                                        size: 18,
                                                        color: theme
                                                            .colorScheme
                                                            .onSurface,
                                                      ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                option,
                                                style: TextStyle(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurface,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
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
                                  onChanged: (value) {
                                    cont.text = value;
                                  },
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Elige una marca o escribe...',
                                    hintStyle: TextStyle(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.3),
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                );
                              },
                        )
                      : rule.target == 'country'
                      ? DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value:
                                Country.values
                                    .map((c) => c.code.toLowerCase())
                                    .contains(cont.text.toLowerCase())
                                ? cont.text.toLowerCase()
                                : null,
                            icon: Icon(
                              Icons.arrow_drop_down_rounded,
                              color: theme.colorScheme.onSurface,
                            ),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                            hint: Text(
                              'Valor',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            isExpanded: true,
                            items: Country.values.map((Country c) {
                              return DropdownMenuItem<String>(
                                value: c.code.toLowerCase(),
                                child: Text(c.displayNameKey.tr()),
                              );
                            }).toList(),
                            onChanged: (String? value) {
                              if (value != null) {
                                setState(() {
                                  cont.text = value;
                                  rule.value = value;
                                });
                              }
                            },
                          ),
                        )
                      : TextField(
                          controller: cont,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Valor',
                            hintStyle: TextStyle(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.3,
                              ),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  onPressed: () => _removeRule(i),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
        BouncingWidget(
          onTap: () {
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
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
                style: BorderStyle.none,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'AÑADIR REGLA',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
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

class _SegmentButton extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BouncingWidget(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.onSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              color: isSelected
                  ? theme.colorScheme.surface
                  : theme.colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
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
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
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
                                ? theme.colorScheme.onSurface
                                : Colors.white,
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
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        if (_ids.isNotEmpty) ...[
          const SizedBox(height: 24),
          ...selectedStations.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    BouncingWidget(
                      onTap: () => _toggle(s.id),
                      child: Icon(
                        Icons.close_rounded,
                        color: theme.colorScheme.onSurface,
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
