import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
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

  @override
  void initState() {
    super.initState();
    _listAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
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
    super.dispose();
  }

  void _openAddDiscount([UserDiscount? existing]) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => AddDiscountScreen(existing: existing),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: anim, curve: Curves.easeOutCubic)),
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDiscount(),
        backgroundColor: theme.colorScheme.primary,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Nueva Tarjeta',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      body: Consumer2<DiscountsProvider, UserDiscountsProvider>(
        builder: (context, provider, userProvider, _) {
          if (provider.loadingState == LoadingState.loading &&
              provider.plans.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.loadingState == LoadingState.error &&
              provider.plans.isEmpty) {
            return _buildErrorState(context, provider);
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // HEADER
              SliverAppBar(
                pinned: true,
                expandedHeight: 140,
                backgroundColor: theme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  title: Text(
                    'Mi Cartera',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  background: Container(color: theme.scaffoldBackgroundColor),
                ),
              ),

              // USER DISCOUNTS (Wallet Cards)
              if (userProvider.discounts.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha:0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.account_balance_wallet_rounded,
                              size: 48, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Cartera vacía',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Añade tus tarjetas de fidelización para que se apliquen los descuentos automáticamente.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 15,
                              color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final discount = userProvider.discounts[index];
                        return AnimatedBuilder(
                          animation: _listAnim,
                          builder: (context, child) {
                            final delay = (index * 0.1).clamp(0.0, 0.6);
                            final end = (delay + 0.4).clamp(0.0, 1.0);
                            final curved = CurvedAnimation(
                                parent: _listAnim,
                                curve: Interval(delay, end, curve: Curves.easeOutBack));
                            return Transform.translate(
                              offset: Offset(0, 50 * (1 - curved.value)),
                              child: Transform.scale(
                                scale: 0.95 + (0.05 * curved.value),
                                child: Opacity(opacity: curved.value.clamp(0.0, 1.0), child: child),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _WalletCard(
                              discount: discount,
                              onTap: () => _openAddDiscount(discount),
                              onToggle: (val) {
                                discount.isEnabled = val;
                                userProvider.updateDiscount(discount.id, discount);
                              },
                              onDelete: () => userProvider.removeDiscount(discount.id),
                            ),
                          ),
                        );
                      },
                      childCount: userProvider.discounts.length,
                    ),
                  ),
                ),

              // MINISTRY SECTION
              if (provider.plans.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: Padding(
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
                ),
                SliverToBoxAdapter(child: const SizedBox(height: 16)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 160,
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: provider.plans.length,
                      itemBuilder: (context, index) {
                        return _MinistryTicket(plan: provider.plans[index]);
                      },
                    ),
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 140)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, DiscountsProvider provider) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded,
              size: 56, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(provider.errorMessage ?? 'unknown_error'.tr()),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: () => provider.fetchDiscounts(),
              child: Text('retry'.tr())),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Wallet Card Design
// ════════════════════════════════════════════════════════════════════════════

class _WalletCard extends StatelessWidget {
  final UserDiscount discount;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _WalletCard({
    required this.discount,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  static const List<List<Color>> _walletGradients = [
    [Color(0xFF1E3C72), Color(0xFF2A5298)], // Deep Blue
    [Color(0xFFFF512F), Color(0xFFDD2476)], // Sunset
    [Color(0xFF00B4DB), Color(0xFF0083B0)], // Ocean
    [Color(0xFF11998E), Color(0xFF38EF7D)], // Emerald
    [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // Purple
    [Color(0xFF232526), Color(0xFF414345)], // Carbon
    [Color(0xFFF2994A), Color(0xFFF2C94C)], // Gold
  ];

  List<Color> _getGradient(String title) {
    final index = title.codeUnits.fold(0, (a, b) => a + b) % _walletGradients.length;
    return _walletGradients[index];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountText = discount.isPercentage
        ? '${discount.amount.toStringAsFixed(1)}%'
        : '${discount.amount.toStringAsFixed(0)} cts/L';

    final logoUrl = discount.rules.isNotEmpty &&
            discount.rules.first.target == 'brand' &&
            discount.rules.first.value != null
        ? BrandService().getLogoUrl(discount.rules.first.value!.toUpperCase())
        : null;

    final grad = _getGradient(discount.title);
    final disabledOpacity = discount.isEnabled ? 1.0 : 0.4;

    return Dismissible(
      key: ValueKey(discount.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 32),
      ),
      onDismissed: (_) => onDelete(),
      child: BouncingWidget(
        onTap: onTap,
        child: Opacity(
          opacity: disabledOpacity,
          child: Container(
            height: 180,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: grad,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: discount.isEnabled
                  ? [
                      BoxShadow(
                        color: grad.last.withValues(alpha:0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      )
                    ]
                  : null,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Stack(
              children: [
                // Background Pattern (subtle circles)
                Positioned(
                  right: -40,
                  top: -40,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha:0.1),
                    ),
                  ),
                ),
                Positioned(
                  right: 60,
                  bottom: -60,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha:0.05),
                    ),
                  ),
                ),

                // Content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo or Generic Icon
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha:0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: logoUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: logoUrl,
                                  fit: BoxFit.contain,
                                  errorWidget: (_, __, ___) => Icon(
                                    Icons.credit_card_rounded,
                                    color: grad.first,
                                    size: 24,
                                  ),
                                )
                              : Icon(
                                  Icons.local_offer_rounded,
                                  color: grad.first,
                                  size: 24,
                                ),
                        ),
                        // Switch embedded in the top right
                        Transform.scale(
                          scale: 0.9,
                          child: Switch(
                            value: discount.isEnabled,
                            onChanged: onToggle,
                            activeThumbColor: Colors.white,
                            activeTrackColor: Colors.white.withValues(alpha:0.3),
                            inactiveThumbColor: Colors.white.withValues(alpha:0.8),
                            inactiveTrackColor: Colors.black.withValues(alpha:0.2),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      discount.title.toUpperCase(),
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
                            discount.rules.isNotEmpty
                                ? discount.rules
                                    .map((r) => r.value ?? '')
                                    .where((v) => v.isNotEmpty)
                                    .join(', ')
                                    .toUpperCase()
                                : 'TODAS LAS GASOLINERAS',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha:0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.0,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          amountText,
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

class _MinistryTicket extends StatelessWidget {
  final DiscountPlan plan;

  const _MinistryTicket({required this.plan});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String amountText = plan.discountAmount > 0
        ? '${plan.discountAmount}${plan.discountType.contains('Porcentaje') ? '%' : 'cts'}'
        : 'Info';

    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha:0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            // Left Accent Strip
            Container(
              width: 6,
              color: AppColors.secondary,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            plan.operatorName,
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
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha:0.15),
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
                    Text(
                      plan.planName,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        plan.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.outline,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
