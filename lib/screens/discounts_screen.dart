/// Redesigned Discounts Screen — two visually distinct sections:
///   • User personal discounts (shown first, theme-primary tonal)
///   • Ministry official plans (collapsible accordion, shown second)
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/discounts_provider.dart';
import '../providers/user_discounts_provider.dart';
import '../providers/gas_stations_provider.dart';
import '../models/user_discount.dart';
import '../models/discount_plan.dart';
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

  @override
  void initState() {
    super.initState();
    _listAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscountsProvider>().fetchDiscounts();
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _listAnim.forward();
      });
    });
  }

  @override
  void dispose() {
    _listAnim.dispose();
    super.dispose();
  }

  void _openAddDiscount([UserDiscount? existing]) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) =>
            AddDiscountScreen(existing: existing),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Consumer2<DiscountsProvider, UserDiscountsProvider>(
        builder: (context, provider, userProvider, _) {
          // Loading state
          if (provider.loadingState == LoadingState.loading &&
              provider.plans.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (provider.loadingState == LoadingState.error &&
              provider.plans.isEmpty) {
            return _buildErrorState(context, provider);
          }

          return CustomScrollView(
            slivers: [
              // ── App bar ────────────────────────────────────────────────────
              SliverAppBar(
                pinned: true,
                expandedHeight: 120,
                backgroundColor: theme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                centerTitle: false,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Text(
                    'discount_plans'.tr(),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  background: Container(color: theme.scaffoldBackgroundColor),
                ),
              ),

              // ── Section A: My Discounts (first) ───────────────────────────
              SliverToBoxAdapter(
                child: _UserDiscountsSection(
                  discounts: userProvider.discounts,
                  listAnim: _listAnim,
                  onAdd: () => _openAddDiscount(),
                  onEdit: (d) => _openAddDiscount(d),
                  onDelete: (d) => userProvider.removeDiscount(d.id),
                ),
              ),

              // ── Section B: Ministry Plans accordion (second) ───────────────
              SliverToBoxAdapter(
                child: _MinistrySection(
                  plans: provider.plans,
                  listAnim: _listAnim,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorState(
      BuildContext context, DiscountsProvider provider) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage ?? 'unknown_error'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => provider.fetchDiscounts(),
              child: Text('retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// User Discounts Section  (shown FIRST)
// ════════════════════════════════════════════════════════════════════════════

class _UserDiscountsSection extends StatelessWidget {
  final List<UserDiscount> discounts;
  final AnimationController listAnim;
  final VoidCallback onAdd;
  final ValueChanged<UserDiscount> onEdit;
  final ValueChanged<UserDiscount> onDelete;

  const _UserDiscountsSection({
    required this.discounts,
    required this.listAnim,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Use app's authentic dusty-blue primary
    final headerBg = isDark
        ? AppColors.primary.withAlpha(30)
        : AppColors.primary.withAlpha(18);
    final primaryColor = AppColors.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: headerBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primaryColor.withAlpha(40),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: primaryColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mis descuentos',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        discounts.isEmpty
                            ? 'Sin descuentos personales'
                            : '${discounts.length} descuento${discounts.length == 1 ? '' : 's'} activo${discounts.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Add button
                BouncingWidget(
                  onTap: onAdd,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Añadir',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          if (discounts.isEmpty)
            _EmptyUserDiscounts(onAdd: onAdd)
          else
            ...discounts.asMap().entries.map((e) {
              final index = e.key;
              final discount = e.value;
              return AnimatedBuilder(
                animation: listAnim,
                builder: (context, child) {
                  final delay =
                      (index * 0.08).clamp(0.0, 0.6);
                  final end = (delay + 0.4).clamp(0.0, 1.0);
                  final progress = listAnim.value < delay
                      ? 0.0
                      : listAnim.value > end
                          ? 1.0
                          : (listAnim.value - delay) /
                              (end - delay);
                  return Transform.translate(
                    offset: Offset(0, 24 * (1 - progress)),
                    child: Opacity(opacity: progress, child: child),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey(discount.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
                    ),
                    onDismissed: (_) => onDelete(discount),
                    child: _UserDiscountCard(
                      discount: discount,
                      onEdit: () => onEdit(discount),
                      onToggle: (val) {
                        discount.isEnabled = val;
                        context.read<UserDiscountsProvider>().updateDiscount(discount.id, discount);
                      },
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _EmptyUserDiscounts extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyUserDiscounts({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withAlpha(25),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.discount_rounded,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Sin descuentos personales',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Añade tus tarjetas de fidelidad o promociones personales para ver los precios con descuento aplicado.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          BouncingWidget(
            onTap: onAdd,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Añadir mi primer descuento',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserDiscountCard extends StatelessWidget {
  final UserDiscount discount;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  const _UserDiscountCard({
    required this.discount,
    required this.onEdit,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountText = discount.isPercentage
        ? '${discount.amount.toStringAsFixed(1)}%'
        : '${discount.amount.toStringAsFixed(0)} cts/L';

    // Try to get logo
    final logoUrl = discount.rules.isNotEmpty &&
            discount.rules.first.target == 'brand' &&
            discount.rules.first.value != null
        ? BrandService().getLogoUrl(
            discount.rules.first.value!.toUpperCase(),
          )
        : null;

    final disabledOpacity = discount.isEnabled ? 1.0 : 0.5;

    return BouncingWidget(
      onTap: onEdit,
      child: Opacity(
        opacity: disabledOpacity,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: discount.isEnabled 
                  ? AppColors.primary.withAlpha(50) 
                  : theme.colorScheme.outlineVariant.withAlpha(50),
              width: discount.isEnabled ? 1.5 : 1,
            ),
            boxShadow: [
              if (discount.isEnabled)
                BoxShadow(
                  color: AppColors.primary.withAlpha(
                    theme.brightness == Brightness.dark ? 20 : 10,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Top accent strip using app primary or grey if disabled
              Container(
                height: 4,
                color: discount.isEnabled ? AppColors.primary : theme.colorScheme.outlineVariant,
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Row(
                  children: [
                    // Logo or icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: discount.isEnabled 
                            ? AppColors.primary.withAlpha(15) 
                            : theme.colorScheme.surfaceContainerHighest.withAlpha(50),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: logoUrl != null
                          ? CachedNetworkImage(
                              imageUrl: logoUrl,
                              fit: BoxFit.contain,
                              errorWidget: (_, _, _) => Icon(
                                Icons.local_offer_rounded,
                                color: discount.isEnabled ? AppColors.primary : theme.colorScheme.outline,
                                size: 24,
                              ),
                            )
                          : Icon(
                              Icons.local_offer_rounded,
                              color: discount.isEnabled ? AppColors.primary : theme.colorScheme.outline,
                              size: 24,
                            ),
                    ),
                    const SizedBox(width: 14),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            discount.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: theme.colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          if (discount.rules.isNotEmpty)
                            Text(
                              discount.rules
                                  .map((r) => r.value ?? '')
                                  .where((v) => v.isNotEmpty)
                                  .join(', '),
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          else
                            Text(
                              'Todas las gasolineras',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          if (discount.stationIds.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${discount.stationIds.length} gasolinera${discount.stationIds.length == 1 ? '' : 's'} específica${discount.stationIds.length == 1 ? '' : 's'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Amount pill + Switch
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: discount.isEnabled 
                                ? AppColors.primary 
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            amountText,
                            style: TextStyle(
                              color: discount.isEnabled ? Colors.white : theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Switch(
                          value: discount.isEnabled,
                          onChanged: onToggle,
                          activeColor: AppColors.primary,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Ministry Section  (accordion, shown SECOND)
// ════════════════════════════════════════════════════════════════════════════

class _MinistrySection extends StatefulWidget {
  final List<DiscountPlan> plans;
  final AnimationController listAnim;

  const _MinistrySection({required this.plans, required this.listAnim});

  @override
  State<_MinistrySection> createState() => _MinistrySectionState();
}

class _MinistrySectionState extends State<_MinistrySection>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _expandController;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _expandAnim = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Sage green tonal for ministry
    final headerBg = isDark
        ? AppColors.secondary.withAlpha(25)
        : AppColors.secondary.withAlpha(35);
    final accentColor = AppColors.secondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Accordion header — tap to expand/collapse
          GestureDetector(
            onTap: _toggle,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: headerBg,
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(16))
                    : BorderRadius.circular(16),
                border: Border.all(
                  color: accentColor.withAlpha(50),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accentColor.withAlpha(40),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: isDark
                          ? accentColor
                          : const Color(0xFF3D7A56), // darker sage for light
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ofertas del Ministerio',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${widget.plans.length} planes oficiales disponibles',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Chevron
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Accordion body
          SizeTransition(
            sizeFactor: _expandAnim,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                border: Border(
                  left: BorderSide(color: accentColor.withAlpha(50)),
                  right: BorderSide(color: accentColor.withAlpha(50)),
                  bottom: BorderSide(color: accentColor.withAlpha(50)),
                ),
              ),
              child: widget.plans.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'no_discount_plans_found'.tr(),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: widget.plans.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      itemBuilder: (context, index) {
                        return _MinistryPlanTile(plan: widget.plans[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MinistryPlanTile extends StatelessWidget {
  final DiscountPlan plan;

  const _MinistryPlanTile({required this.plan});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String amountText = plan.discountAmount > 0
        ? '${plan.discountAmount}${plan.discountType.contains('Porcentaje') ? '%' : '¢'}'
        : 'Consultar';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Operator name + plan details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.operatorName,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  plan.planName,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  plan.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (plan.validDate.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 11,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        plan.validDate,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Amount badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withAlpha(60),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.secondary.withAlpha(80),
              ),
            ),
            child: Text(
              amountText,
              style: TextStyle(
                color: theme.brightness == Brightness.dark
                    ? AppColors.secondary
                    : const Color(0xFF2E6B47),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
