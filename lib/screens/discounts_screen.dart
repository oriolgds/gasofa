import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../providers/discounts_provider.dart';
import '../providers/user_discounts_provider.dart';
import '../models/user_discount.dart';
import '../models/discount_plan.dart';
import '../providers/gas_stations_provider.dart';
import '../screens/add_discount_screen.dart';
import '../widgets/bouncing_widget.dart';
import '../services/brand_service.dart';
import '../config/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DiscountsScreen extends StatefulWidget {
  const DiscountsScreen({super.key});

  @override
  State<DiscountsScreen> createState() => _DiscountsScreenState();
}

class _DiscountsScreenState extends State<DiscountsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _listAnim;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _listAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscountsProvider>().fetchDiscounts();
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) _listAnim.forward();
      });
    });
  }

  @override
  void dispose() {
    _listAnim.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openAddDiscount([UserDiscount? existing]) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim, secondaryAnim) =>
            AddDiscountScreen(existing: existing),
        transitionsBuilder: (context, anim, secondaryAnim, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return PopScope(
      canPop: !_isSearching,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isSearching) {
          setState(() {
            _isSearching = false;
            _searchQuery = '';
            _searchController.clear();
          });
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openAddDiscount(),
          backgroundColor: theme.colorScheme.primary,
          elevation: 4,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            'Nueva Tarjeta',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        body: Consumer2<DiscountsProvider, UserDiscountsProvider>(
          builder: (context, provider, userProvider, _) {
            return CustomScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              slivers: [
                // HEADER
                SliverAppBar(
                  pinned: true,
                  expandedHeight: _isSearching ? 180 : 140,
                  backgroundColor: theme.scaffoldBackgroundColor,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  actions: [
                    IconButton(
                      icon: Icon(_isSearching ? Icons.close : Icons.search),
                      onPressed: () {
                        setState(() {
                          if (_isSearching) {
                            _isSearching = false;
                            _searchQuery = '';
                            _searchController.clear();
                          } else {
                            _isSearching = true;
                          }
                        });
                      },
                    ),
                  ],
                  bottom: _isSearching
                      ? PreferredSize(
                          preferredSize: const Size.fromHeight(60),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 16,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Buscar tarjeta...',
                                  hintStyle: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                              ),
                            ),
                          ),
                        )
                      : null,
                  flexibleSpace: LayoutBuilder(
                    builder: (context, constraints) {
                      final top = constraints.biggest.height;
                      final statusBarHeight = MediaQuery.of(
                        context,
                      ).padding.top;
                      final collapsedHeight =
                          kToolbarHeight +
                          statusBarHeight +
                          (_isSearching ? 60 : 0);
                      final expandedHeight =
                          (_isSearching ? 180.0 : 140.0) + statusBarHeight;

                      double t = 0.0;
                      if (top <= collapsedHeight) {
                        t = 1.0;
                      } else if (top >= expandedHeight) {
                        t = 0.0;
                      } else {
                        t =
                            (1.0 -
                                    ((top - collapsedHeight) /
                                        (expandedHeight - collapsedHeight)))
                                .clamp(0.0, 1.0);
                      }

                      final leftPadding = 24.0 + (32.0 * t);
                      final bottomPadding =
                          16.0 - (4.0 * t) + (_isSearching ? 60 : 0);

                      return FlexibleSpaceBar(
                        titlePadding: EdgeInsets.fromLTRB(
                          leftPadding,
                          0,
                          24,
                          bottomPadding,
                        ),
                        title: Text(
                          'Mi Cartera',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        background: Container(
                          color: theme.scaffoldBackgroundColor,
                        ),
                      );
                    },
                  ),
                ),

                // USER DISCOUNTS (Wallet Cards)
                Builder(
                  builder: (context) {
                    if (userProvider.discounts.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.account_balance_wallet_rounded,
                                  size: 48,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Cartera vacía',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Añade tus tarjetas de fidelización para que se apliquen los descuentos automáticamente.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: _AnimatedWalletCards(
                          discounts: userProvider.discounts,
                          isSearching: _isSearching,
                          searchQuery: _searchQuery,
                          isLandscape: isLandscape,
                          onDelete: (d) {
                            final removed = d;
                            userProvider.removeDiscount(d.id);
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Eliminado: ${d.title}',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                action: SnackBarAction(
                                  label: 'Deshacer',
                                  textColor: theme.colorScheme.primary,
                                  onPressed: () =>
                                      userProvider.addDiscount(removed),
                                ),
                              ),
                            );
                          },
                          onToggle: (d, val) {
                            d.isEnabled = val;
                            userProvider.updateDiscount(d.id, d);
                          },
                          onTap: (d) => _openAddDiscount(d),
                          listAnim: _listAnim,
                        ),
                      ),
                    );
                  },
                ),

                // MINISTRY SECTION
                if (provider.loadingState == LoadingState.loading &&
                    provider.plans.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (provider.plans.isNotEmpty) ...[
                  SliverAnimatedOpacity(
                    opacity: _isSearching ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Planes Oficiales',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                  SliverAnimatedOpacity(
                    opacity: _isSearching ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    sliver: isLandscape
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final double maxWidth = constraints.maxWidth;
                                  final int cols = maxWidth > 1200
                                      ? 3
                                      : (maxWidth > 600 ? 2 : 1);
                                  final itemWidth =
                                      (maxWidth - (cols - 1) * 16) / cols;
                                  return Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    children: provider.plans.map((plan) {
                                      return SizedBox(
                                        width: itemWidth,
                                        child: _MinistryTicket(plan: plan),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                return _MinistryTicket(
                                  plan: provider.plans[index],
                                );
                              }, childCount: provider.plans.length),
                            ),
                          ),
                  ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 140)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CardLayoutInfo {
  final bool isMatch;
  final int displayIndex;
  _CardLayoutInfo({required this.isMatch, required this.displayIndex});
}

class _AnimatedWalletCards extends StatelessWidget {
  final List<UserDiscount> discounts;
  final bool isSearching;
  final String searchQuery;
  final bool isLandscape;
  final Function(UserDiscount) onDelete;
  final Function(UserDiscount, bool) onToggle;
  final Function(UserDiscount) onTap;
  final AnimationController listAnim;

  const _AnimatedWalletCards({
    required this.discounts,
    required this.isSearching,
    required this.searchQuery,
    required this.isLandscape,
    required this.onDelete,
    required this.onToggle,
    required this.onTap,
    required this.listAnim,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        int matchCount = 0;
        int nonMatchCount = 0;
        List<_CardLayoutInfo> layoutInfos = [];

        for (final d in discounts) {
          bool isMatch = false;
          if (!isSearching) {
            isMatch = true;
          } else if (searchQuery.isNotEmpty) {
            final query = searchQuery.toLowerCase();
            if (d.title.toLowerCase().contains(query)) {
              isMatch = true;
            } else {
              // Check brand and other non-hidden rules
              final rulesLabel = d.rules
                  .where((r) => r.target != null && !r.target!.startsWith('_'))
                  .map((r) => r.value ?? '')
                  .join(' ')
                  .toLowerCase();

              // Check discount amounts (cents and percentages)
              double c = d.isPercentage ? 0.0 : d.amount;
              double p = d.isPercentage ? d.amount : 0.0;
              for (var r in d.rules) {
                if (r.target == '_percent') {
                  p += double.tryParse(r.value ?? '0') ?? 0;
                }
                if (r.target == '_cents') {
                  c += double.tryParse(r.value ?? '0') ?? 0;
                }
              }
              final amountStr =
                  '${c > 0 ? c.toStringAsFixed(0) : ''} ${p > 0 ? p.toStringAsFixed(0) : ''}';

              isMatch = rulesLabel.contains(query) || amountStr.contains(query);
            }
          } else {
            isMatch = false;
          }

          if (isMatch) {
            layoutInfos.add(
              _CardLayoutInfo(isMatch: true, displayIndex: matchCount),
            );
            matchCount++;
          } else {
            layoutInfos.add(
              _CardLayoutInfo(isMatch: false, displayIndex: nonMatchCount),
            );
            nonMatchCount++;
          }
        }

        double cardHeight = 200.0;
        double spacingY = 16.0;
        double matchingHeight = 0;

        if (isLandscape) {
          matchingHeight = ((matchCount + 1) ~/ 2) * (cardHeight + spacingY);
        } else {
          matchingHeight = matchCount * (cardHeight + spacingY);
        }

        bool showNoResults = matchCount == 0 && searchQuery.isNotEmpty;
        double stackStartY = matchingHeight;
        if (showNoResults) {
          stackStartY += 80.0;
        } else if (matchCount > 0) {
          stackStartY += 32.0;
        }

        double stackSpacing = 16.0;
        double nonMatchingHeight = nonMatchCount > 0
            ? cardHeight + ((nonMatchCount - 1) * stackSpacing)
            : 0;
        double totalHeight = stackStartY + nonMatchingHeight + spacingY;

        return TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          tween: Tween<double>(begin: totalHeight, end: totalHeight),
          builder: (context, height, child) {
            return SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (showNoResults)
                    Positioned(
                      top: 20,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          'No hay resultados',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ...List.generate(discounts.length, (i) {
                    final discount = discounts[i];
                    final info = layoutInfos[i];

                    double top, left, width;
                    bool isGrayedOut =
                        isSearching && searchQuery.isNotEmpty && !info.isMatch;

                    if (info.isMatch) {
                      if (isLandscape) {
                        int col = info.displayIndex % 2;
                        int row = info.displayIndex ~/ 2;
                        width = (maxWidth - 16) / 2;
                        left = col * (width + 16);
                        top = row * (cardHeight + spacingY);
                      } else {
                        width = maxWidth;
                        left = 0;
                        top = info.displayIndex * (cardHeight + spacingY);
                      }
                    } else {
                      width = isLandscape ? maxWidth * 0.6 : maxWidth;
                      left = (maxWidth - width) / 2;
                      top = stackStartY + (info.displayIndex * stackSpacing);
                    }

                    return AnimatedPositioned(
                      key: ValueKey(discount.id),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      top: top,
                      left: left,
                      width: width,
                      child: AnimatedBuilder(
                        animation: listAnim,
                        builder: (context, child) {
                          final delay = (i * 0.1).clamp(0.0, 0.6);
                          final end = (delay + 0.4).clamp(0.0, 1.0);
                          final curved = CurvedAnimation(
                            parent: listAnim,
                            curve: Interval(
                              delay,
                              end,
                              curve: Curves.easeOutBack,
                            ),
                          );
                          return Transform.translate(
                            offset: Offset(0, 50 * (1 - curved.value)),
                            child: Transform.scale(
                              scale: 0.95 + (0.05 * curved.value),
                              child: Opacity(
                                opacity: curved.value.clamp(0.0, 1.0),
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.only(bottom: spacingY),
                          child: _WalletCard(
                            discount: discount,
                            isGrayedOut: isGrayedOut,
                            isSearching: isSearching,
                            onTap: () => onTap(discount),
                            onToggle: (val) => onToggle(discount, val),
                            onDelete: () => onDelete(discount),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Shared Tilt Controller — one accelerometer sub for ALL cards
// ════════════════════════════════════════════════════════════════════════════

class _TiltData {
  final double pitch;
  final double roll;
  const _TiltData(this.pitch, this.roll);
}

class _TiltController extends ValueNotifier<_TiltData> {
  static _TiltController? _instance;
  static int _refCount = 0;

  StreamSubscription<AccelerometerEvent>? _sub;

  factory _TiltController() {
    _instance ??= _TiltController._internal();
    return _instance!;
  }

  _TiltController._internal() : super(const _TiltData(0.0, 0.0)) {
    try {
      _sub =
          accelerometerEventStream(
            samplingPeriod: const Duration(
              milliseconds: 16,
            ), // 60Hz for fluid updates
          ).listen((event) {
            final old = value;
            // Normalize to [-1,1] and apply a dead-zone to ignore small trembles
            var rawPitch = (event.y / 9.8).clamp(-1.0, 1.0);
            var rawRoll = (event.x / 9.8).clamp(-1.0, 1.0);
            const deadZone = 0.08;
            if (rawPitch.abs() < deadZone) rawPitch = 0.0;
            if (rawRoll.abs() < deadZone) rawRoll = 0.0;
            // Clamp range — allows noticeable tilt but caps extremes
            final targetPitch = rawPitch.clamp(-0.8, 0.8);
            final targetRoll = rawRoll.clamp(-0.8, 0.8);
            // Smooth interpolation — responsive but not jittery
            final newPitch =
                ui.lerpDouble(old.pitch, targetPitch, 0.15) ?? old.pitch;
            final newRoll =
                ui.lerpDouble(old.roll, targetRoll, 0.15) ?? old.roll;
            value = _TiltData(newPitch, newRoll);
          });
    } catch (_) {}
  }

  void acquire() => _refCount++;

  void release() {
    _refCount--;
    if (_refCount <= 0) {
      _sub?.cancel();
      _sub = null;
      _instance = null;
      dispose();
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Removed _ShimmerFlarePainter to optimize performance by utilizing cached gradients

// ════════════════════════════════════════════════════════════════════════════
// Wallet Card Design (optimized)
// ════════════════════════════════════════════════════════════════════════════

class _WalletCard extends StatefulWidget {
  final UserDiscount discount;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final bool isGrayedOut;
  final bool isSearching;

  const _WalletCard({
    required this.discount,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
    this.isGrayedOut = false,
    this.isSearching = false,
  });

  @override
  State<_WalletCard> createState() => _WalletCardState();
}

class _WalletCardState extends State<_WalletCard> {
  late _TiltController _tilt;
  late final ValueNotifier<_TiltData> _localTilt;

  // Cached computed values — only recomputed on widget update
  late List<Color> _grad;
  late String _amountText;
  late String? _logoUrl;
  late String _rulesLabel;

  @override
  void initState() {
    super.initState();
    _tilt = _TiltController()..acquire();
    _localTilt = ValueNotifier(const _TiltData(0, 0));
    _tilt.addListener(_onTiltUpdate);
    _computeCachedValues();
  }

  void _onTiltUpdate() {
    if (!widget.isGrayedOut) {
      _localTilt.value = _tilt.value;
    } else if (_localTilt.value.pitch != 0 || _localTilt.value.roll != 0) {
      _localTilt.value = const _TiltData(0, 0);
    }
  }

  bool _hasRulesChanged(
    List<DiscountRule> oldRules,
    List<DiscountRule> newRules,
  ) {
    if (oldRules.length != newRules.length) return true;
    for (int i = 0; i < oldRules.length; i++) {
      if (oldRules[i].target != newRules[i].target ||
          oldRules[i].value != newRules[i].value ||
          oldRules[i].logicalOperator != newRules[i].logicalOperator) {
        return true;
      }
    }
    return false;
  }

  @override
  void didUpdateWidget(covariant _WalletCard old) {
    super.didUpdateWidget(old);
    // Recompute only when the discount data actually changes
    if (old.discount.id != widget.discount.id ||
        old.discount.title != widget.discount.title ||
        old.discount.amount != widget.discount.amount ||
        old.discount.isPercentage != widget.discount.isPercentage ||
        old.discount.colorIndex != widget.discount.colorIndex ||
        old.discount.isEnabled != widget.discount.isEnabled ||
        _hasRulesChanged(old.discount.rules, widget.discount.rules)) {
      _computeCachedValues();
    }
  }

  void _computeCachedValues() {
    _grad = _resolveGradient();
    _amountText = _buildAmountText();
    _logoUrl = _buildLogoUrl();
    _rulesLabel = _buildRulesLabel();
  }

  List<Color> _resolveGradient() {
    if (widget.discount.colorIndex != null &&
        widget.discount.colorIndex! >= 0 &&
        widget.discount.colorIndex! < AppColors.walletGradients.length) {
      return AppColors.walletGradients[widget.discount.colorIndex!];
    }
    final newIndex = Random().nextInt(AppColors.walletGradients.length);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.discount.colorIndex = newIndex;
        context.read<UserDiscountsProvider>().updateDiscount(
          widget.discount.id,
          widget.discount,
        );
      }
    });
    return AppColors.walletGradients[newIndex];
  }

  String _buildAmountText() {
    double c = widget.discount.isPercentage ? 0.0 : widget.discount.amount;
    double p = widget.discount.isPercentage ? widget.discount.amount : 0.0;
    for (var r in widget.discount.rules) {
      if (r.target == '_percent') p += double.tryParse(r.value ?? '0') ?? 0;
      if (r.target == '_cents') c += double.tryParse(r.value ?? '0') ?? 0;
    }
    if (c > 0 && p > 0) {
      return '${c.toStringAsFixed(0)}cts + ${p.toStringAsFixed(p.truncateToDouble() == p ? 0 : 1)}%';
    } else if (c > 0) {
      return '${c.toStringAsFixed(0)} cts/L';
    } else if (p > 0) {
      return '${p.toStringAsFixed(p.truncateToDouble() == p ? 0 : 1)}%';
    }
    return '0';
  }

  String? _buildLogoUrl() {
    if (widget.discount.rules.isNotEmpty &&
        widget.discount.rules.first.target == 'brand' &&
        widget.discount.rules.first.value != null) {
      final countryCode = context
          .read<GasStationsProvider>()
          .selectedCountry
          .code;
      return BrandService().getLogoUrl(
        widget.discount.rules.first.value!.toUpperCase(),
        countryCode: countryCode,
      );
    }
    return null;
  }

  String _buildRulesLabel() {
    if (widget.discount.rules.isNotEmpty) {
      final label = widget.discount.rules
          .where((r) => r.target != null && !r.target!.startsWith('_'))
          .map((r) => r.value ?? '')
          .where((v) => v.isNotEmpty)
          .join(', ')
          .toUpperCase();
      if (label.isNotEmpty) return label;
    }
    return 'TODAS LAS GASOLINERAS';
  }

  @override
  void dispose() {
    _tilt.removeListener(_onTiltUpdate);
    _tilt.release();
    _localTilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabledOpacity = (widget.discount.isEnabled || widget.isSearching)
        ? 1.0
        : 0.4;

    // Static card content — does NOT rebuild on tilt changes
    final cardContent = Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: _grad,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: widget.discount.isEnabled
            ? [
                BoxShadow(
                  color: _grad.last.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Parallax decorative circles + shimmer — all move with tilt
            ValueListenableBuilder<_TiltData>(
              valueListenable: _localTilt,
              builder: (context, tilt, child) {
                return Stack(
                  children: [
                    // Big circle — moves opposite to tilt (background parallax)
                    Positioned(
                      right: -50 + tilt.roll * 20,
                      top: -50 + tilt.pitch * 20,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x1AFFFFFF),
                        ),
                      ),
                    ),
                    // Small circle — moves more (foreground parallax)
                    Positioned(
                      left: -30 - tilt.roll * 30,
                      bottom: -30 - tilt.pitch * 30,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x0DFFFFFF),
                        ),
                      ),
                    ),
                    // Radial glow shimmer
                    Positioned(
                      left: -200,
                      top: -200,
                      right: -200,
                      bottom: -200,
                      child: FractionalTranslation(
                        translation: Offset(tilt.roll * 0.8, -tilt.pitch * 0.8),
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Color(0x30FFFFFF),
                                Color(0x10FFFFFF),
                                Color(0x00FFFFFF),
                              ],
                              stops: [0.0, 0.5, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            // Card content — fully static
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: _logoUrl != null
                            ? CachedNetworkImage(
                                imageUrl: _logoUrl!,
                                fit: BoxFit.contain,
                                errorListener: (_) {},
                                errorWidget: (context, error, stackTrace) =>
                                    Icon(
                                      Icons.credit_card_rounded,
                                      color: _grad.first,
                                      size: 24,
                                    ),
                              )
                            : Icon(
                                Icons.style_rounded,
                                color: _grad.first,
                                size: 28,
                              ),
                      ),
                      Transform.scale(
                        scale: 0.9,
                        child: Switch(
                          value: widget.discount.isEnabled,
                          onChanged: widget.onToggle,
                          activeThumbColor: Colors.white,
                          activeTrackColor: Colors.black.withValues(
                            alpha: 0.25,
                          ),
                          inactiveThumbColor: Colors.white.withValues(
                            alpha: 0.8,
                          ),
                          inactiveTrackColor: Colors.black.withValues(
                            alpha: 0.5,
                          ),
                          trackOutlineColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? Colors.white.withValues(alpha: 0.7)
                                : Colors.black.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    widget.discount.title.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _rulesLabel,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _amountText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Dismissible(
      key: ValueKey(widget.discount.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(top: 24, bottom: 24, left: 16),
        padding: const EdgeInsets.only(right: 28),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 36),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: RepaintBoundary(
        child: ValueListenableBuilder<_TiltData>(
          valueListenable: _localTilt,
          builder: (_, tilt, child) {
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(tilt.pitch * 0.4)
              ..rotateY(tilt.roll * 0.4);
            return Transform(
              transform: transform,
              alignment: FractionalOffset.center,
              child: child,
            );
          },
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: disabledOpacity,
            child: Stack(
              children: [
                BouncingWidget(
                  scaleFactor: 0.95,
                  onTap: widget.onTap,
                  child: cardContent,
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: BoxDecoration(
                        color: widget.isGrayedOut
                            ? Colors.black.withValues(alpha: 0.6)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Ministry Ticket Design
// ════════════════════════════════════════════════════════════════════════════

class _MinistryTicket extends StatefulWidget {
  final DiscountPlan plan;

  const _MinistryTicket({required this.plan});

  @override
  State<_MinistryTicket> createState() => _MinistryTicketState();
}

class _MinistryTicketState extends State<_MinistryTicket> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String amountText = widget.plan.discountAmount > 0
        ? '${widget.plan.discountAmount}${widget.plan.discountType.contains('Porcentaje') ? '%' : 'cts'}'
        : 'Info';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Accent Strip
              Container(width: 6, color: AppColors.secondary),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.plan.operatorName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  amountText,
                                  style: TextStyle(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.plan.planName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                widget.plan.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.outline,
                                  height: 1.4,
                                ),
                                maxLines: _isExpanded ? null : 2,
                                overflow: _isExpanded
                                    ? null
                                    : TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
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
