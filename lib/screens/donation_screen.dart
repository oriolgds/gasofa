import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../providers/purchase_provider.dart';
import '../widgets/bouncing_widget.dart';
import '../config/constants.dart';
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
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('donation_screen_title'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Consumer<PurchaseProvider>(
        builder: (context, provider, child) {
          // Listen for errors and success to show corresponding popups
          if (provider.errorMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(provider.errorMessage!),
                  backgroundColor: AppColors.priceHigh,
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 10.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Pulsing Heart Header
                      Center(
                        child: ScaleTransition(
                          scale: _heartScale,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 20),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? Colors.pink.withValues(alpha: 0.1)
                                  : Colors.pink.withValues(alpha: 0.05),
                            ),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: isDark
                                  ? const Color(0xFFFF4081)
                                  : const Color(0xFFE91E63),
                              size: 72,
                            ),
                          ),
                        ),
                      ),

                      // Server Maintenance / Info Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: isDark
                                ? [
                                    const Color(0xFF1E272C),
                                    const Color(0xFF263238),
                                  ]
                                : [
                                    AppColors.gradientStart,
                                    AppColors.gradientEnd,
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.3 : 0.05,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.dns_rounded,
                                  color: isDark
                                      ? AppColors.primaryLight
                                      : AppColors.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  tr('donation_why_title'),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              tr('donation_why_text'),
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Store Unavailable Warning
                      if (!provider.isAvailable && !provider.loading)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20.0),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.priceHigh.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.priceHigh.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppColors.priceHigh,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    tr('donation_store_unavailable'),
                                    style: const TextStyle(
                                      color: AppColors.priceHigh,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Donation Tiers Header
                      Text(
                        tr('donations'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Tiers list
                      _buildDonationTiers(context, provider),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              // Full Screen Loading Indicator overlay
              if (provider.loading)
                Container(
                  color: Colors.black.withValues(alpha: 0.5),
                  child: Center(
                    child: Card(
                      color: theme.cardColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32.0,
                          vertical: 24.0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(
                              tr('donation_loading'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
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
    // Fallsback configurations in case Play Store products are empty/not ready
    final List<Map<String, dynamic>> fallbackTiers = [
      {
        'id': 'coffee_1',
        'title': tr('donation_option_1'),
        'subtitle': tr('donation_option_1_subtitle'),
        'icon': Icons.coffee_rounded,
        'colors': [
          const Color(0xFFE6A07E),
          const Color(0xFFC78261),
        ], // Bronze/Coffee
      },
      {
        'id': 'soda_2',
        'title': tr('donation_option_2'),
        'subtitle': tr('donation_option_2_subtitle'),
        'icon': Icons.local_drink_rounded,
        'colors': [
          const Color(0xFFA8C8A8),
          const Color(0xFF7CA87C),
        ], // Silver/Soda Green
      },
      {
        'id': 'menu_5',
        'title': tr('donation_option_5'),
        'subtitle': tr('donation_option_5_subtitle'),
        'icon': Icons.local_dining_rounded,
        'colors': [
          const Color(0xFFF9D976),
          const Color(0xFFE9B646),
        ], // Gold/Combo Meal
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: fallbackTiers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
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
          // to avoid contradiction when showing the actual Google Play store price (which includes taxes)
          final localTitle = tier['title'] as String;
          final parts = localTitle.split(' - ');
          final cleanLocalTitle = parts.length > 1
              ? parts.sublist(1).join(' - ')
              : localTitle;
          displayTitle = '${storeProduct.price} - $cleanLocalTitle';
        }

        final bool isEnabled = provider.isAvailable && (!provider.loading);

        return BouncingWidget(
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
          child: Opacity(
            opacity: isEnabled ? 1.0 : 0.6,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: tier['colors'] as List<Color>,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (tier['colors'] as List<Color>)[1].withValues(
                      alpha: 0.3,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      tier['icon'] as IconData,
                      color: Colors.white,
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
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tier['subtitle'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ],
              ),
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
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondary.withValues(alpha: 0.2),
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.priceExcellent,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  tr('donation_success_title'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  tr('donation_success'),
                  style: TextStyle(
                    fontSize: 15,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                BouncingWidget(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 32,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tr('close'),
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
