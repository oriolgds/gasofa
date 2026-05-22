/// A hub screen for secondary navigation items
library;

import 'package:flutter/material.dart';
import 'about_screen.dart';
import 'discounts_screen.dart';
import 'announcements_screen.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/update_service.dart';
import '../providers/tutorial_provider.dart';
import 'eu_stats_screen.dart';
import 'donation_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/bouncing_widget.dart';
import '../services/analytics_service.dart';

class MoreMenuScreen extends StatefulWidget {
  const MoreMenuScreen({super.key});

  @override
  State<MoreMenuScreen> createState() => _MoreMenuScreenState();
}

class _MoreMenuScreenState extends State<MoreMenuScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: isLandscape
              ? null // In landscape the side nav replaces the app bar
              : AppBar(
                  title: Text('more_options'.tr()),
                  backgroundColor: theme.scaffoldBackgroundColor,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  surfaceTintColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  centerTitle: true,
                  titleTextStyle: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          body: Consumer<UpdateService>(
            builder: (context, updateService, _) {
              // Split the menu cards into sections
              final mainMenuCards = <_MenuCardData>[
                _MenuCardData(
                  title: 'language'.tr(),
                  subtitle: _getLanguageName(context.locale.languageCode),
                  icon: Icons.language_rounded,
                  color: Colors.teal,
                  onTap: () => _showLanguageDialog(context),
                ),
                _MenuCardData(
                  title: 'discount_plans'.tr(),
                  subtitle: 'discount_plans_subtitle'.tr(),
                  icon: Icons.local_offer_rounded,
                  color: theme.colorScheme.primary,
                  onTap: () {
                    AnalyticsService.logPageView('discounts');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DiscountsScreen(),
                      ),
                    );
                  },
                ),
                if (isLandscape)
                  _MenuCardData(
                    title: 'announcements'.tr(),
                    subtitle: 'announcements_subtitle'.tr(),
                    icon: Icons.card_giftcard_rounded,
                    color: Colors.pink,
                    onTap: () {
                      AnalyticsService.logPageView('announcements');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AnnouncementsScreen(),
                        ),
                      );
                    },
                  ),
                _MenuCardData(
                  title: 'eu_stats'.tr(),
                  subtitle: 'eu_stats_subtitle'.tr(),
                  icon: Icons.bar_chart_rounded,
                  color: theme.colorScheme.secondary,
                  onTap: () {
                    AnalyticsService.logPageView('eu_stats');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EuStatsScreen(),
                      ),
                    );
                  },
                ),
                _MenuCardData(
                  title: 'about_gasofa'.tr(),
                  subtitle: 'about_gasofa_subtitle'.tr(),
                  icon: Icons.info_outline_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                  onTap: () {
                    AnalyticsService.logPageView('about');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutScreen(),
                      ),
                    );
                  },
                ),
              ];

              final communityMenuCards = <_MenuCardData>[
                _MenuCardData(
                  title: 'suggestions_feedback'.tr(),
                  subtitle: 'suggestions_feedback_subtitle'.tr(),
                  icon: Icons.feedback_outlined,
                  color: Colors.amber,
                  onTap: () => _showContactOptionsBottomSheet(context),
                ),
                _MenuCardData(
                  title: 'rate_app'.tr(),
                  subtitle: 'rate_app_subtitle'.tr(),
                  icon: Icons.star_outline_rounded,
                  color: Colors.orange,
                  onTap: () async {
                    final Uri url = Uri.parse(
                      'https://play.google.com/store/apps/details?id=com.oriolgds.gasofa',
                    );
                    if (!await launchUrl(
                      url,
                      mode: LaunchMode.externalApplication,
                    )) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('could_not_open_store'.tr()),
                          ),
                        );
                      }
                    }
                  },
                ),
                _MenuCardData(
                  title: 'share_with_friends'.tr(),
                  subtitle: 'share_with_friends_subtitle'.tr(),
                  icon: Icons.share_rounded,
                  color: Colors.blueAccent,
                  onTap: () {
                    SharePlus.instance.share(
                      ShareParams(
                        text: 'share_text'.tr(),
                        subject: 'share_subject'.tr(),
                      ),
                    );
                  },
                ),
                if (isLandscape)
                  _MenuCardData(
                    title: 'telegram_bot'.tr(),
                    subtitle: 'telegram_bot_subtitle'.tr(),
                    icon: Icons.telegram,
                    color: const Color(0xFF0088cc),
                    onTap: () async {
                      final Uri url = Uri.parse('https://t.me/appgasofa_bot');
                      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('could_not_open_link'.tr())),
                          );
                        }
                      }
                    },
                  ),
                _MenuCardData(
                  title: 'replay_tutorial'.tr(),
                  subtitle: 'replay_tutorial_subtitle'.tr(),
                  icon: Icons.school_rounded,
                  color: Colors.deepPurple,
                  onTap: () async {
                    final tutorial = context.read<TutorialProvider>();
                    await tutorial.resetTutorial();
                    if (!context.mounted) return;
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    tutorial.startTutorial();
                  },
                ),
              ];

              if (isLandscape) {
                // ── Landscape: 2-column grid ────────────────────────────
                return CustomScrollView(
                  slivers: [
                    if (updateService.updateAvailable)
                      SliverPadding(
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 12,
                          left: 16,
                          right: 16,
                          bottom: 16,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: _buildUpdateBanner(context, theme, updateService),
                        ),
                      ),
                    SliverPadding(
                      padding: EdgeInsets.only(
                        top: updateService.updateAvailable
                            ? 0
                            : MediaQuery.of(context).padding.top + 12,
                        left: 16,
                        right: 16,
                        bottom: 16,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 3.4,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final card = mainMenuCards[index];
                            return _buildMenuCard(
                              context,
                              title: card.title,
                              subtitle: card.subtitle,
                              icon: card.icon,
                              color: card.color,
                              onTap: card.onTap,
                            );
                          },
                          childCount: mainMenuCards.length,
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 24,
                        bottom: 12,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildSectionHeader(
                          context,
                          'community_and_support'.tr(),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        bottom: 16,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _buildDonationBanner(context, theme),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 3.4,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final card = communityMenuCards[index];
                            return _buildMenuCard(
                              context,
                              title: card.title,
                              subtitle: card.subtitle,
                              icon: card.icon,
                              color: card.color,
                              onTap: card.onTap,
                            );
                          },
                          childCount: communityMenuCards.length,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(32),
                      ),
                    ),
                  ],
                );
              }

              // ── Portrait: original single-column list ───────────────
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                children: [
                  if (updateService.updateAvailable) ...[
                    _buildUpdateBanner(context, theme, updateService),
                    const SizedBox(height: 16),
                  ],
                  ...mainMenuCards.expand((card) {
                    final isAbout = card.title == 'about_gasofa'.tr();
                    return [
                      if (isAbout) ...[
                        _buildTelegramBanner(context, theme),
                        const SizedBox(height: 16),
                      ],
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildMenuCard(
                          context,
                          title: card.title,
                          subtitle: card.subtitle,
                          icon: card.icon,
                          color: card.color,
                          onTap: card.onTap,
                        ),
                      ),
                    ];
                  }),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildSectionHeader(
                      context,
                      'community_and_support'.tr(),
                    ),
                  ),
                  _buildDonationBanner(context, theme),
                  const SizedBox(height: 24),
                  ...communityMenuCards.map((card) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildMenuCard(
                          context,
                          title: card.title,
                          subtitle: card.subtitle,
                          icon: card.icon,
                          color: card.color,
                          onTap: card.onTap,
                        ),
                      )),
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(100),
                  ),
                ],
              );
            },
          ),
    );
  }


  Widget _buildTelegramBanner(BuildContext context, ThemeData theme) {
    return BouncingWidget(
      onTap: () async {
        final Uri url = Uri.parse('https://t.me/appgasofa_bot');
        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('could_not_open_link'.tr())),
            );
          }
        }
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF2AABEE),
              Color(0xFF0088cc),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0088cc).withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(20),
                ),
              ),
            ),
            Positioned(
              left: -20,
              bottom: -40,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(20),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -6 * _animationController.value),
                        child: child,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.telegram,
                        color: Color(0xFF0088cc),
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'telegram_bot'.tr(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'telegram_bot_subtitle'.tr(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationBanner(BuildContext context, ThemeData theme) {
    return BouncingWidget(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DonationScreen(),
          ),
        );
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFF06292),
              Color(0xFFE91E63),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE91E63).withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(20),
                ),
              ),
            ),
            Positioned(
              left: -20,
              bottom: -40,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(20),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.volunteer_activism_rounded,
                      color: Color(0xFFE91E63),
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'donations'.tr(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'donations_subtitle'.tr(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpdateBanner(
    BuildContext context,
    ThemeData theme,
    UpdateService updateService,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.redAccent.withAlpha(200),
            Colors.deepOrangeAccent.withAlpha(200),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withAlpha(40),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.system_update_rounded,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'update_available'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'update_ready_text'.tr(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BouncingWidget(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => updateService.startFlexibleUpdate(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'update_now'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    Key? key,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isEnabled = onTap != null;

    return BouncingWidget(
      key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withAlpha(50),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isEnabled
                    ? color.withAlpha(26)
                    : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isEnabled
                    ? color
                    : theme.colorScheme.onSurfaceVariant.withAlpha(150),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isEnabled
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant.withAlpha(150),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isEnabled)
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.outline,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurfaceVariant.withAlpha(180),
        letterSpacing: 1.2,
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'es':
        return 'Español';
      case 'en':
        return 'English';
      case 'pt':
        return 'Português';
      case 'it':
        return 'Italiano';
      case 'fr':
        return 'Français';
      case 'ca':
        return 'Català';
      case 'eu':
        return 'Euskara';
      case 'gl':
        return 'Galego';
      default:
        return 'Español';
    }
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('language'.tr()),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption(context, dialogContext, 'es', 'Español'),
              _buildLanguageOption(context, dialogContext, 'en', 'English'),
              _buildLanguageOption(context, dialogContext, 'pt', 'Português'),
              _buildLanguageOption(context, dialogContext, 'it', 'Italiano'),
              _buildLanguageOption(context, dialogContext, 'fr', 'Français'),
              _buildLanguageOption(context, dialogContext, 'ca', 'Català'),
              _buildLanguageOption(context, dialogContext, 'eu', 'Euskara'),
              _buildLanguageOption(context, dialogContext, 'gl', 'Galego'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageOption(
    BuildContext context,
    BuildContext dialogContext,
    String code,
    String name,
  ) {
    final isSelected = context.locale.languageCode == code;
    return ListTile(
      title: Text(name),
      trailing:
          isSelected ? const Icon(Icons.check, color: Colors.teal) : null,
      onTap: () async {
        await context.setLocale(Locale(code));
        if (dialogContext.mounted) {
          Navigator.pop(dialogContext);
        }
      },
    );
  }

  void _showContactOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'contact_options'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.assignment, color: Colors.blue),
                  title: Text('google_form'.tr()),
                  subtitle: Text('google_form_subtitle'.tr()),
                  onTap: () async {
                    Navigator.pop(bottomSheetContext);
                    final Uri url = Uri.parse('https://forms.gle/sRTuce1tD5XhEZFd8');
                    if (!await launchUrl(url)) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('could_not_open_link'.tr())),
                        );
                      }
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.email, color: Colors.red),
                  title: Text('email'.tr()),
                  subtitle: const Text('appgasofa@gmail.com'),
                  onTap: () async {
                    Navigator.pop(bottomSheetContext);
                    final Uri url = Uri.parse('mailto:appgasofa@gmail.com');
                    if (!await launchUrl(url)) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('could_not_open_link'.tr())),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Simple data holder for menu card items used in both portrait list and
/// landscape grid layouts.
class _MenuCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _MenuCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
