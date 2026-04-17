import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/discounts_provider.dart';
import '../providers/user_discounts_provider.dart';
import '../providers/gas_stations_provider.dart'; // For LoadingState enum
import 'package:easy_localization/easy_localization.dart';
import '../models/user_discount.dart';
import '../widgets/add_user_discount_dialog.dart';

class DiscountsScreen extends StatefulWidget {
  const DiscountsScreen({super.key});

  @override
  State<DiscountsScreen> createState() => _DiscountsScreenState();
}

class _DiscountsScreenState extends State<DiscountsScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch discounts when the screen is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscountsProvider>().fetchDiscounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('discount_plans'.tr()),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        titleTextStyle: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddUserDiscountDialog(context),
        tooltip: 'Add Personal Discount',
        child: const Icon(Icons.add),
      ),
      body: Consumer2<DiscountsProvider, UserDiscountsProvider>(
        builder: (context, provider, userProvider, child) {
          if (provider.loadingState == LoadingState.loading || userProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.loadingState == LoadingState.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage ?? 'unknown_error'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 16,
                      ),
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

          return CustomScrollView(
            slivers: [
              if (userProvider.discounts.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Your Discounts',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final discount = userProvider.discounts[index];
                      return _buildUserDiscountCard(context, discount, userProvider);
                    },
                    childCount: userProvider.discounts.length,
                  ),
                ),
              ),
              if (provider.plans.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Official Offers',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final plan = provider.plans[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildDiscountCard(context, plan),
                      );
                    },
                    childCount: provider.plans.length,
                  ),
                ),
              ),
              if (provider.plans.isEmpty && userProvider.discounts.isEmpty)
                SliverFillRemaining(
                  child: Center(child: Text('no_discount_plans_found'.tr())),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildUserDiscountCard(BuildContext context, UserDiscount discount, UserDiscountsProvider userProvider) {
    final theme = Theme.of(context);
    final String amountText = discount.isPercentage ? '${discount.amount}%' : '${discount.amount}€/L';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(discount.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(discount.rules.map((r) => '${r.target} = ${r.value}').join(' ${discount.rules.isNotEmpty ? discount.rules.first.logicalOperator ?? "AND" : ""} ')),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                amountText,
                style: TextStyle(color: theme.colorScheme.onSecondary, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              onPressed: () => userProvider.removeDiscount(discount.id),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddUserDiscountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddUserDiscountDialog(),
    );
  }

  Widget _buildDiscountCard(BuildContext context, discountPlan) {
    final theme = Theme.of(context);
    final String amountText = discountPlan.discountAmount > 0
        ? '${discountPlan.discountAmount}${discountPlan.discountType.contains('Porcentaje') ? '%' : '€'}'
        : 'consult'.tr();

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withAlpha(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Operator and Amount
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.primary.withAlpha(20),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_gas_station_rounded,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          discountPlan.operatorName.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    amountText,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body with Plan Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  discountPlan.planName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  discountPlan.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Footer info: Date and Audience
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.group_rounded,
                      size: 16,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        discountPlan.targetAudience,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
