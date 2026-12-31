import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../providers/purchase_provider.dart';
import '../config/design_tokens.dart';
import '../widgets/app_ui.dart';
import '../services/analytics_service.dart';

class DonationScreen extends StatefulWidget {
  const DonationScreen({super.key});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logPageView('donations');

    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _heartScale = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _heartController, curve: Curves.easeInOutSine),
    );

    // Reset success state on enter
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PurchaseProvider>().resetPurchaseSuccess();
    });
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScreen(
      title: tr('donation_screen_title'),
      backgroundColor: theme.colorScheme.surface,
      body: Consumer<PurchaseProvider>(
        builder: (context, provider, child) {
          // Listen for errors and success to show corresponding popups
          if (provider.errorMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    provider.errorMessage!,
                    style: TextStyle(color: theme.colorScheme.onError),
                  ),
                  backgroundColor: theme.colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              provider.clearError();
            });
          }

          if (provider.purchaseSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showSuccessDialog(context);
              provider.resetPurchaseSuccess();
            });
          }

          return Stack(
            children: [
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Center(
                        child: ScaleTransition(
                          scale: _heartScale,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 20),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.errorContainer,
                            ),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: theme.colorScheme.onErrorContainer,
                              size: 72,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SectionHeader(
                      title: tr('donation_why_title'),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    ),
                    Padding(
                      padding: AppDesign.sectionPadding,
                      child: AppCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: AppDesign.rounded(
                                  AppDesign.controlRadius,
                                ),
                              ),
                              child: Icon(
                                Icons.dns_rounded,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                tr('donation_why_text'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!provider.isAvailable && !provider.loading)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: AppCard(
                          color: theme.colorScheme.errorContainer,
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tr('donation_store_unavailable'),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onErrorContainer,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    SectionHeader(
                      title: tr('donations'),
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    ),
                    Padding(
                      padding: AppDesign.sectionPadding,
                      child: _buildDonationTiers(context, provider),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              if (provider.loading)
                Container(
                  color: theme.colorScheme.scrim.withValues(alpha: 0.5),
                  child: Center(
                    child: AppCard(
                      color: theme.colorScheme.surfaceContainerHigh,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            tr('donation_loading'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDonationTiers(BuildContext context, PurchaseProvider provider) {
    // Fallback configurations in case Play Store products are empty/not ready
    final List<Map<String, dynamic>> fallbackTiers = [
      {
        'id': 'coffee_1',
        'title': tr('donation_option_1'),
        'subtitle': tr('donation_option_1_subtitle'),
        'icon': Icons.coffee_rounded,
      },
      {
        'id': 'soda_2',
        'title': tr('donation_option_2'),
        'subtitle': tr('donation_option_2_subtitle'),
        'icon': Icons.local_drink_rounded,
      },
      {
        'id': 'menu_5',
        'title': tr('donation_option_5'),
        'subtitle': tr('donation_option_5_subtitle'),
        'icon': Icons.local_dining_rounded,
      },
    ];
    final theme = Theme.of(context);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: fallbackTiers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tier = fallbackTiers[index];
        final productId = tier['id'] as String;

        // Try to match the store product
        final matches = provider.products.where((p) => p.id == productId);
        final ProductDetails? storeProduct = matches.isNotEmpty
            ? matches.first
            : null;

        String displayTitle = tier['title'] as String;
        if (storeProduct != null) {
          // Extract the localized option name without the hardcoded "X € -" prefix
          // to avoid contradiction when showing the actual Google Play store price
          final localTitle = tier['title'] as String;
          final parts = localTitle.split(' - ');
          final cleanLocalTitle = parts.length > 1
              ? parts.sublist(1).join(' - ')
              : localTitle;
          displayTitle = '${storeProduct.price} - $cleanLocalTitle';
        }

        final isEnabled = provider.isAvailable && !provider.loading;
        final containerColor = switch (index) {
          0 => theme.colorScheme.primaryContainer,
          1 => theme.colorScheme.secondaryContainer,
          _ => theme.colorScheme.tertiaryContainer,
        };
        final onContainerColor = switch (index) {
          0 => theme.colorScheme.onPrimaryContainer,
          1 => theme.colorScheme.onSecondaryContainer,
          _ => theme.colorScheme.onTertiaryContainer,
        };

        return Opacity(
          opacity: isEnabled ? 1.0 : 0.6,
          child: AppCard(
            onTap: isEnabled
                ? () {
                    if (storeProduct != null) {
                      provider.buyDonation(storeProduct);
                    } else {
                      // Try to trigger manually if product isn't found but store is available
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('donation_error')),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                : null,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: containerColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    tier['icon'] as IconData,
                    color: onContainerColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tier['subtitle'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primaryContainer,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: theme.colorScheme.onPrimaryContainer,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  tr('donation_success_title'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  tr('donation_success'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('close')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
