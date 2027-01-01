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
import '../config/design_tokens.dart';
import '../widgets/app_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DiscountsScreen extends StatefulWidget {
  const DiscountsScreen({super.key});

  @override
  State<DiscountsScreen> createState() => _DiscountsScreenState();
}

class _DiscountsScreenState extends State<DiscountsScreen>
    with TickerProviderStateMixin {
  late AnimationController _listAnim;
  late AnimationController _plansAnim;
  bool _cardsAnimStarted = false;
  bool _cardsAnimFinished = false;
  bool _plansAnimStarted = false;
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  UserDiscount? _expandedDiscount;
  UserDiscount? _draftDiscount;
  final ValueNotifier<UserDiscount?> _draftPreview =
      ValueNotifier<UserDiscount?>(null);
  bool _isCreatingCard = false;

  @override
  void initState() {
    super.initState();
    _listAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _plansAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _listAnim.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _cardsAnimFinished = true;
        _startPlansAnimationIfReady();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscountsProvider>().fetchDiscounts();
    });
  }

  void _startPlansAnimationIfReady() {
    if (!mounted || _plansAnimStarted || !_cardsAnimFinished) return;
    if (context.read<DiscountsProvider>().plans.isEmpty) return;

    _plansAnimStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) _plansAnim.forward();
      });
    });
  }

  @override
  void dispose() {
    _listAnim.dispose();
    _plansAnim.dispose();
    _draftPreview.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCardEdit(UserDiscount discount) {
    setState(() {
      final shouldCollapse =
          !_isCreatingCard && _expandedDiscount?.id == discount.id;
      _isCreatingCard = false;
      if (shouldCollapse) {
        _expandedDiscount = null;
        _draftDiscount = null;
        _draftPreview.value = null;
      } else {
        _expandedDiscount = discount;
        _draftDiscount = discount;
        _draftPreview.value = discount;
      }
    });
  }

  void _startNewCard() {
    final draft = UserDiscount(
      colorIndex: Random().nextInt(AppColors.walletGradients.length),
    );
    setState(() {
      _expandedDiscount = null;
      _isCreatingCard = true;
      _draftDiscount = draft;
      _draftPreview.value = draft;
    });
  }

  void _collapseCardEditor() {
    setState(() {
      _expandedDiscount = null;
      _draftDiscount = null;
      _draftPreview.value = null;
      _isCreatingCard = false;
    });
  }

  void _updateDraft(UserDiscount draft) {
    if (!mounted || (_expandedDiscount == null && !_isCreatingCard)) return;
    _draftDiscount = draft;
    _draftPreview.value = draft;
  }

  void _deleteDiscount(UserDiscount discount) {
    final userProvider = context.read<UserDiscountsProvider>();
    final index = userProvider.discounts.indexWhere(
      (d) => d.id == discount.id,
    );
    final removed = index >= 0 ? userProvider.discounts[index] : discount;

    _collapseCardEditor();
    userProvider.removeDiscount(removed.id);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Eliminado: ${removed.title}'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () => userProvider.restoreDiscount(removed, index),
        ),
      ),
    );
  }

  /// Official plans entrance: each ticket fades in while sliding up from the
  /// right, staggered by index. Driven by one shared controller so the
  /// animation never replays on rebuilds.
  Widget _buildAnimatedPlanTicket(DiscountPlan plan, int index) {
    return AnimatedBuilder(
      animation: _plansAnim,
      builder: (context, child) {
        final delay = (index * 0.07).clamp(0.0, 0.42);
        final curved = CurvedAnimation(
          parent: _plansAnim,
          curve: Interval(
            delay,
            (delay + 0.58).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic,
          ),
        );
        final progress = curved.value.clamp(0.0, 1.0);
        final remaining = 1 - progress;
        if (progress == 1) return child!;
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(64 * remaining, 16 * remaining),
            child: Transform.scale(
              scale: 0.98 + (0.02 * progress),
              child: child,
            ),
          ),
        );
      },
      child: _MinistryTicket(plan: plan),
    );
  }

  Widget _buildAnimatedPlansHeader() {
    return AnimatedBuilder(
      animation: _plansAnim,
      builder: (context, child) {
        final curved = CurvedAnimation(
          parent: _plansAnim,
          curve: const Interval(
            0.0,
            0.35,
            curve: Curves.easeOutCubic,
          ),
        );
        final progress = curved.value.clamp(0.0, 1.0);
        if (progress == 1) return child!;
        final remaining = 1 - progress;
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(32 * remaining, 0),
            child: child,
          ),
        );
      },
      child: const SectionHeader(
        title: 'Planes Oficiales',
        padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
      ),
    );
  }

  Widget _buildCardsHeader() {
    if (!_isSearching) {
      return const SectionHeader(
        title: 'Mis tarjetas',
        padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
      );
    }

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Buscar tarjeta...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpiar búsqueda',
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                      _searchController.clear();
                    });
                  },
                  icon: const Icon(Icons.clear_rounded),
                ),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHigh,
          border: OutlineInputBorder(
            borderRadius: AppDesign.rounded(AppDesign.chipRadius),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  void _toggleSearch() {
    setState(() {
      if (_isSearching) {
        _isSearching = false;
        _searchQuery = '';
        _searchController.clear();
      } else {
        _isSearching = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return PopScope(
      canPop: !_isSearching && _expandedDiscount == null && !_isCreatingCard,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isSearching) {
          setState(() {
            _isSearching = false;
            _searchQuery = '';
            _searchController.clear();
          });
        } else {
          _collapseCardEditor();
        }
      },
      child: AppScreen(
        title: 'Mi Cartera',
        backgroundColor: theme.colorScheme.surface,
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Cerrar búsqueda' : 'Buscar tarjeta',
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: _toggleSearch,
          ),
        ],
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _startNewCard,
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nueva Tarjeta'),
        ),
        body: Consumer2<DiscountsProvider, UserDiscountsProvider>(
          builder: (context, provider, userProvider, _) {
            // Start the cards entrance once, when cards first become available
            // (they load asynchronously after the screen opens).
            if (userProvider.discounts.isNotEmpty &&
                !_cardsAnimStarted &&
                !_cardsAnimFinished) {
              _cardsAnimStarted = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Future.delayed(const Duration(milliseconds: 150), () {
                  if (mounted) _listAnim.forward();
                });
              });
            } else if (!userProvider.isLoading &&
                userProvider.discounts.isEmpty &&
                !_cardsAnimStarted) {
              // An empty wallet has no card entrance to wait for.
              _cardsAnimStarted = true;
              _cardsAnimFinished = true;
            }
            _startPlansAnimationIfReady();
            return CustomScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildCardsHeader()),
                if (userProvider.discounts.isEmpty &&
                    !_isCreatingCard &&
                    _expandedDiscount == null)
                  SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Cartera vacía',
                      message:
                          'Añade tus tarjetas de fidelización para que se apliquen los descuentos automáticamente.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: _AnimatedWalletCards(
                        discounts: userProvider.discounts,
                        isSearching: _isSearching,
                        searchQuery: _searchQuery,
                        isLandscape: isLandscape,
                        expanded: _expandedDiscount,
                        draft: _draftDiscount,
                        draftPreview: _draftPreview,
                        isCreating: _isCreatingCard,
                        onDraftChanged: _updateDraft,
                        onToggleExpand: _toggleCardEdit,
                        onCollapse: _collapseCardEditor,
                        onDelete: _deleteDiscount,
                        onToggle: (d, val) {
                          d.isEnabled = val;
                          userProvider.updateDiscount(d.id, d);
                        },
                        listAnim: _listAnim,
                      ),
                    ),
                  ),
                if (provider.loadingState == LoadingState.loading &&
                    provider.plans.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (provider.plans.isNotEmpty && !_isSearching) ...[
                  SliverToBoxAdapter(
                    child: _buildAnimatedPlansHeader(),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: isLandscape
                        ? SliverToBoxAdapter(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final maxWidth = constraints.maxWidth;
                                final cols = maxWidth > 1200
                                    ? 3
                                    : (maxWidth > 600 ? 2 : 1);
                                final itemWidth =
                                    (maxWidth - (cols - 1) * 16) / cols;
                                return Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  children: provider.plans
                                      .asMap()
                                      .entries
                                      .map(
                                        (entry) => SizedBox(
                                          width: itemWidth,
                                          child: _buildAnimatedPlanTicket(
                                            entry.value,
                                            entry.key,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildAnimatedPlanTicket(
                                  provider.plans[index],
                                  index,
                                ),
                              ),
                              childCount: provider.plans.length,
                            ),
                          ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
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
  final AnimationController listAnim;
  final UserDiscount? expanded;
  final UserDiscount? draft;
  final ValueNotifier<UserDiscount?> draftPreview;
  final bool isCreating;
  final ValueChanged<UserDiscount> onDraftChanged;
  final Function(UserDiscount) onToggleExpand;
  final VoidCallback onCollapse;

  const _AnimatedWalletCards({
    required this.discounts,
    required this.isSearching,
    required this.searchQuery,
    required this.isLandscape,
    required this.onDelete,
    required this.onToggle,
    required this.listAnim,
    required this.expanded,
    required this.draft,
    required this.draftPreview,
    required this.isCreating,
    required this.onDraftChanged,
    required this.onToggleExpand,
    required this.onCollapse,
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

        final isExpanded = expanded != null || isCreating;
        final hasExpandedCard = !isCreating &&
            discounts.any((d) => d.id == expanded?.id);
        final showStandalonePreview = isExpanded &&
            draft != null &&
            (isCreating || !hasExpandedCard);
        final stackHeight = isExpanded ? cardHeight : totalHeight;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: stackHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (showStandalonePreview)
                    Positioned(
                      top: 0,
                      left: 0,
                      width: maxWidth,
                      child: _buildDraftWalletCard(
                        fallback: draft!,
                        onTap: onCollapse,
                        onDelete: onCollapse,
                      ),
                    ),
                  if (showNoResults && !isExpanded)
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
                    final isSelectedCard =
                        !isCreating && expanded?.id == discount.id;
                    final isDraftCard = isSelectedCard && draft != null;
                    final isDropped = isExpanded && !isSelectedCard;
                    final isGrayedOut =
                        isSearching &&
                        searchQuery.isNotEmpty &&
                        !info.isMatch;

                    double top, left, width;
                    if (isExpanded) {
                      if (isSelectedCard) {
                        top = 0;
                        left = 0;
                        width = maxWidth;
                      } else {
                        // The other cards drop down and fade out so only the
                        // selected card stays at the top.
                        top = cardHeight + 24 + i * 12;
                        left = 0;
                        width = maxWidth;
                      }
                    } else if (info.isMatch) {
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
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: isDropped ? 0 : 1,
                        child: IgnorePointer(
                          ignoring: isDropped,
                          child: AnimatedBuilder(
                            animation: listAnim,
                            builder: (context, child) {
                              final cardCount = discounts.length;
                              final slide = CurvedAnimation(
                                parent: listAnim,
                                curve: const Interval(
                                  0.0,
                                  0.30,
                                  curve: Curves.easeOutCubic,
                                ),
                              );
                              final slideProgress =
                                  slide.value.clamp(0.0, 1.0);
                              final dropStagger = cardCount <= 1
                                  ? 0.0
                                  : 0.36 / (cardCount - 1);
                              final dropIndex = cardCount - 1 - i;
                              final dropDelay =
                                  0.30 + (dropIndex * dropStagger);
                              final drop = CurvedAnimation(
                                parent: listAnim,
                                curve: Interval(
                                  dropDelay,
                                  (dropDelay + 0.34).clamp(0.0, 1.0),
                                  curve: Curves.bounceOut,
                                ),
                              );
                              final dropProgress = i == 0
                                  ? 1.0
                                  : drop.value.clamp(0.0, 1.0);
                              if (slideProgress == 1 && dropProgress == 1) {
                                return child!;
                              }

                              // The deck slides left-to-right. The first card
                              // stays at the top; the others drop fully opaque.
                              final stackTop = i * 8.0;
                              final dropRemaining = 1 - dropProgress;
                              final slideOffset =
                                  -(maxWidth + 80) * (1 - slideProgress);
                              final offset = Offset(
                                ((-left) * dropRemaining) + slideOffset,
                                (stackTop - top) * dropRemaining,
                              );

                              return Transform.translate(
                                offset: offset,
                                child: child,
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.only(bottom: spacingY),
                              child: isDraftCard
                                  ? _buildDraftWalletCard(
                                      fallback: discount,
                                      onTap: () => onToggleExpand(discount),
                                      onDelete: () => onDelete(discount),
                                    )
                                  : _WalletCard(
                                      discount: discount,
                                      isGrayedOut: isGrayedOut,
                                      isSearching: isSearching,
                                      onTap: () => onToggleExpand(discount),
                                      onToggle: (val) =>
                                          onToggle(discount, val),
                                      onDelete: () => onDelete(discount),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (isExpanded) ...[
              const SizedBox(height: 16),
              _buildEditSection(),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDraftWalletCard({
    required UserDiscount fallback,
    required VoidCallback onTap,
    required VoidCallback onDelete,
  }) {
    return ValueListenableBuilder<UserDiscount?>(
      valueListenable: draftPreview,
      builder: (context, currentDraft, _) {
        return _WalletCard(
          discount: currentDraft ?? fallback,
          isPreview: true,
          onTap: onTap,
          onToggle: (_) {},
          onDelete: onDelete,
        );
      },
    );
  }

  Widget _buildEditSection() {
    final editDraft = draft ?? expanded;
    if (editDraft == null) {
      return const SizedBox.shrink();
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  expanded == null ? 'Nueva tarjeta' : 'Editar tarjeta',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: onCollapse,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DiscountEditForm(
            key: ValueKey('discount-editor-${editDraft.id}'),
            existing: expanded,
            draft: editDraft,
            onChanged: onDraftChanged,
            onDelete: onDelete,
            onDone: onCollapse,
          ),
        ],
      ),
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
            var newPitch =
                ui.lerpDouble(old.pitch, targetPitch, 0.15) ?? old.pitch;
            var newRoll =
                ui.lerpDouble(old.roll, targetRoll, 0.15) ?? old.roll;
            // Snap when close so a still device stops emitting updates (and
            // rebuilding every card) once the tilt settles.
            if ((newPitch - targetPitch).abs() < 0.005) {
              newPitch = targetPitch;
            }
            if ((newRoll - targetRoll).abs() < 0.005) {
              newRoll = targetRoll;
            }
            if (newPitch == old.pitch && newRoll == old.roll) return;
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
  final bool isPreview;
  final bool isGrayedOut;
  final bool isSearching;

  const _WalletCard({
    required this.discount,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
    this.isPreview = false,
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
        old.discount.stationIds.length != widget.discount.stationIds.length ||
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
    final gradients = AppColors.walletGradients;
    final colorIndex = widget.discount.colorIndex;
    if (colorIndex != null &&
        colorIndex >= 0 &&
        colorIndex < gradients.length) {
      return gradients[colorIndex];
    }
    // Discounts loaded before gradients were assigned get a stable index
    // derived from their id; the provider assigns and persists indexes on
    // load/add, so building a card never triggers provider updates.
    return gradients[widget.discount.id.abs() % gradients.length];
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
    if (widget.discount.stationIds.isNotEmpty) {
      final count = widget.discount.stationIds.length;
      return count == 1 ? '1 GASOLINERA' : '$count GASOLINERAS';
    }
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
        borderRadius: AppDesign.rounded(AppDesign.cardRadius),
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
        borderRadius: AppDesign.rounded(AppDesign.cardRadius),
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
              padding: AppDesign.cardPadding,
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
                          onChanged: widget.isPreview ? null : widget.onToggle,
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
                    widget.discount.title.isEmpty
                        ? 'NUEVA TARJETA'
                        : widget.discount.title.toUpperCase(),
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

    final card = RepaintBoundary(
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
                      borderRadius: AppDesign.rounded(AppDesign.cardRadius),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.isPreview) {
      return card;
    }

    return Dismissible(
      key: ValueKey(widget.discount.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(top: 24, bottom: 24, left: 16),
        padding: const EdgeInsets.only(right: 28),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 36),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: card,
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
    final colorScheme = theme.colorScheme;
    final amountText = widget.plan.discountAmount > 0
        ? '${widget.plan.discountAmount}${widget.plan.discountType.contains('Porcentaje') ? '%' : 'cts'}'
        : 'Info';

    return AppCard(
      onTap: () {
        setState(() => _isExpanded = !_isExpanded);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: AppDesign.rounded(2),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.plan.operatorName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: AppDesign.rounded(AppDesign.chipRadius),
                      ),
                      child: Text(
                        amountText,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.plan.planName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AnimatedSize(
                  duration: AppDesign.mediumAnimation,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.plan.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                      maxLines: _isExpanded ? null : 2,
                      overflow: _isExpanded ? null : TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            _isExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
