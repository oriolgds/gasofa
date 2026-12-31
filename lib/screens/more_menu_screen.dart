/// A hub for secondary navigation and support actions.
library;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/analytics_service.dart';
import '../services/update_service.dart';
import '../providers/tutorial_provider.dart';
import '../config/design_tokens.dart';
import '../widgets/app_ui.dart';
import 'about_screen.dart';
import 'announcements_screen.dart';
import 'discounts_screen.dart';
import 'donation_screen.dart';
import 'eu_stats_screen.dart';

class MoreMenuScreen extends StatelessWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateService>(
      builder: (context, updateService, _) {
        final generalItems = [
          _MoreMenuItem(
            title: 'language'.tr(),
            subtitle: _getLanguageName(context.locale.languageCode),
            icon: Icons.language_rounded,
            onTap: () => _showLanguageDialog(context),
          ),
        ];
        final discoverItems = [
          _MoreMenuItem(
            title: 'discount_plans'.tr(),
            subtitle: 'discount_plans_subtitle'.tr(),
            icon: Icons.local_offer_rounded,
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
          _MoreMenuItem(
            title: 'announcements'.tr(),
            subtitle: 'announcements_subtitle'.tr(),
            icon: Icons.card_giftcard_rounded,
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
          _MoreMenuItem(
            title: 'eu_stats'.tr(),
            subtitle: 'eu_stats_subtitle'.tr(),
            icon: Icons.bar_chart_rounded,
            onTap: () {
              AnalyticsService.logPageView('eu_stats');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EuStatsScreen()),
              );
            },
          ),
        ];
        final communityItems = [
          _MoreMenuItem(
            title: 'suggestions_feedback'.tr(),
            subtitle: 'suggestions_feedback_subtitle'.tr(),
            icon: Icons.feedback_outlined,
            onTap: () => _showContactOptionsBottomSheet(context),
          ),
          _MoreMenuItem(
            title: 'rate_app'.tr(),
            subtitle: 'rate_app_subtitle'.tr(),
            icon: Icons.star_outline_rounded,
            onTap: () => _launch(
              context,
              'https://play.google.com/store/apps/details?id=com.oriolgds.gasofa',
            ),
          ),
          _MoreMenuItem(
            title: 'share_with_friends'.tr(),
            subtitle: 'share_with_friends_subtitle'.tr(),
            icon: Icons.share_rounded,
            onTap: () {
              SharePlus.instance.share(
                ShareParams(
                  text: 'share_text'.tr(),
                  subject: 'share_subject'.tr(),
                ),
              );
            },
          ),
          _MoreMenuItem(
            title: 'official_website'.tr(),
            subtitle: 'official_website_subtitle'.tr(),
            icon: Icons.public_rounded,
            onTap: () => _launch(context, 'https://gasofa.tech'),
          ),
          _MoreMenuItem(
            title: 'telegram_bot'.tr(),
            subtitle: 'telegram_bot_subtitle'.tr(),
            icon: Icons.telegram,
            onTap: () => _launch(context, 'https://t.me/appgasofa_bot'),
          ),
        ];
        final aboutItems = [
          _MoreMenuItem(
            title: 'replay_tutorial'.tr(),
            subtitle: 'replay_tutorial_subtitle'.tr(),
            icon: Icons.school_rounded,
            onTap: () => _replayTutorial(context),
          ),
          _MoreMenuItem(
            title: 'about_gasofa'.tr(),
            subtitle: 'about_gasofa_subtitle'.tr(),
            icon: Icons.info_outline_rounded,
            onTap: () {
              AnalyticsService.logPageView('about');
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (updateService.updateAvailable) ...[
                      _buildUpdateBanner(context, updateService),
                      const SizedBox(height: 8),
                    ],
                    _buildMenuSection(
                      context,
                      'general'.tr(),
                      generalItems,
                      isFirst: true,
                    ),
                    _buildMenuSection(context, 'discover'.tr(), discoverItems),
                    _buildMenuSection(
                      context,
                      'community_and_support'.tr(),
                      communityItems,
                      header: _buildDonationBanner(context),
                    ),
                    _buildMenuSection(
                      context,
                      'about_and_help'.tr(),
                      aboutItems,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    String title,
    List<_MoreMenuItem> items, {
    Widget? header,
    bool isFirst = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          padding: EdgeInsets.fromLTRB(0, isFirst ? 0 : 24, 0, 8),
        ),
        if (header != null) ...[header, const SizedBox(height: 8)],
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Icon(
                    item.icon,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: item.onTap,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateBanner(BuildContext context, UpdateService updateService) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.all(Radius.circular(AppDesign.cardRadius)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.system_update_rounded,
                color: theme.colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'update_available'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'update_ready_text'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => updateService.startFlexibleUpdate(),
            child: Text('update_now'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationBanner(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DonationScreen()),
        );
      },
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Icon(
              Icons.volunteer_activism_rounded,
              color: theme.colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'donations'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text('donations_subtitle'.tr()),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  Future<void> _replayTutorial(BuildContext context) async {
    final tutorial = context.read<TutorialProvider>();
    await tutorial.resetTutorial();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    tutorial.startTutorial();
  }

  Future<void> _launch(BuildContext context, String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('could_not_open_link'.tr())));
    }
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('language'.tr()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                _LanguageOption(code: 'es', name: 'Español'),
                _LanguageOption(code: 'en', name: 'English'),
                _LanguageOption(code: 'pt', name: 'Português'),
                _LanguageOption(code: 'it', name: 'Italiano'),
                _LanguageOption(code: 'fr', name: 'Français'),
                _LanguageOption(code: 'ca', name: 'Català'),
                _LanguageOption(code: 'eu', name: 'Euskara'),
                _LanguageOption(code: 'gl', name: 'Galego'),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContactOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'contact_options'.tr(),
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.assignment_outlined),
                  title: Text('google_form'.tr()),
                  subtitle: Text('google_form_subtitle'.tr()),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _launch(context, 'https://forms.gle/sRTuce1tD5XhEZFd8');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text('email'.tr()),
                  subtitle: const Text('appgasofa@gmail.com'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _launch(context, 'mailto:appgasofa@gmail.com');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getLanguageName(String code) {
    return switch (code) {
      'en' => 'English',
      'pt' => 'Português',
      'it' => 'Italiano',
      'fr' => 'Français',
      'ca' => 'Català',
      'eu' => 'Euskara',
      'gl' => 'Galego',
      _ => 'Español',
    };
  }
}

class _MoreMenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MoreMenuItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _LanguageOption extends StatelessWidget {
  final String code;
  final String name;

  const _LanguageOption({required this.code, required this.name});

  @override
  Widget build(BuildContext context) {
    final isSelected = context.locale.languageCode == code;
    return ListTile(
      title: Text(name),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: () async {
        await context.setLocale(Locale(code));
        if (context.mounted) Navigator.pop(context);
      },
    );
  }
}
