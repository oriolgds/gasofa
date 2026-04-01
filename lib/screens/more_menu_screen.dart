/// A hub screen for secondary navigation items
library;

import 'package:flutter/material.dart';
import 'about_screen.dart';
import 'discounts_screen.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/update_service.dart';
import '../services/preferences_service.dart';
import 'eu_stats_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'station_detail_screen.dart';
import '../providers/gas_stations_provider.dart';
import 'package:provider/provider.dart';
import '../models/gas_station.dart';

class MoreMenuScreen extends StatefulWidget {
  final bool isActive;

  const MoreMenuScreen({super.key, this.isActive = false});

  @override
  State<MoreMenuScreen> createState() => _MoreMenuScreenState();
}

class _MoreMenuScreenState extends State<MoreMenuScreen> {
  final GlobalKey _statsKey = GlobalKey();
  final GlobalKey _discountsKey = GlobalKey();
  TutorialCoachMark? _tutorialCoachMark;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndShowTutorial();
      });
    }
  }

  @override
  void didUpdateWidget(MoreMenuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _checkAndShowTutorial();
    }
  }

  Future<void> _checkAndShowTutorial() async {
    final prefs = await PreferencesService.getInstance();
    if (!prefs.hasSeenMoreTutorial && mounted) {
      _showTutorial();
      prefs.setHasSeenMoreTutorial();
    }
  }

  void _showTutorial() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _createTutorial();
      _tutorialCoachMark?.show(context: context);
    });
  }

  void _createTutorial() {
    _tutorialCoachMark = TutorialCoachMark(
      targets: _createTargets(),
      colorShadow: Colors.black,
      textSkip: "tutorial_skip".tr(),
      paddingFocus: 10,
      opacityShadow: 0.8,
      onSkip: () {
        PreferencesService.getInstance().then((prefs) => prefs.skipAllTutorials());
        return true;
      },
      onFinish: () {
        _navigateToDummyDetailScreen();
      },
      onClickTarget: (target) {
        if (target.keyTarget == _statsKey) {
           _navigateToDummyDetailScreen();
        }
      },
      onClickOverlay: (target) {
        if (target.keyTarget == _statsKey) {
           _navigateToDummyDetailScreen();
        }
      },
    );
  }

  void _navigateToDummyDetailScreen() {
    final provider = context.read<GasStationsProvider>();
    GasStation? dummyStation;
    if (provider.filteredStations.isNotEmpty) {
      dummyStation = provider.filteredStations.first;
    } else {
      dummyStation = GasStation(
        id: 'dummy',
        name: 'Gasolinera de ejemplo',
        brand: 'Ejemplo',
        address: 'Calle Ejemplo 123',
        locality: 'Ejemplo',
        province: 'Ejemplo',
        latitude: 0,
        longitude: 0,
        schedule: 'L-D: 24H',
      );
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StationDetailScreen(station: dummyStation!),
      ),
    );
  }

  List<TargetFocus> _createTargets() {
    List<TargetFocus> targets = [];

    targets.add(
      TargetFocus(
        identify: "discounts_target",
        keyTarget: _discountsKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "tutorial_discounts".tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );

    targets.add(
      TargetFocus(
        identify: "stats_target",
        keyTarget: _statsKey,
        alignSkip: Alignment.topRight,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            builder: (context, controller) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "tutorial_more".tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20.0,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );

    return targets;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('more_options'.tr()),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: theme.colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Consumer<UpdateService>(
        builder: (context, updateService, _) {
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            children: [
              if (updateService.updateAvailable) ...[
                _buildUpdateBanner(context, theme, updateService),
                const SizedBox(height: 16),
              ],
              _buildMenuCard(
                context,
                title: 'language'.tr(),
                subtitle: _getLanguageName(context.locale.languageCode),
                icon: Icons.language_rounded,
                color: Colors.teal,
                onTap: () {
                  _showLanguageDialog(context);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                key: _discountsKey,
                title: 'discount_plans'.tr(),
                subtitle: 'discount_plans_subtitle'.tr(),
                icon: Icons.local_offer_rounded,
                color: theme.colorScheme.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DiscountsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                key: _statsKey,
                title: 'eu_stats'.tr(),
                subtitle: 'eu_stats_subtitle'.tr(),
                icon: Icons.bar_chart_rounded,
                color: theme.colorScheme.secondary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EuStatsScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                title: 'about_gasofa'.tr(),
                subtitle: 'about_gasofa_subtitle'.tr(),
                icon: Icons.info_outline_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'community_and_support'.tr(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurfaceVariant.withAlpha(150),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              _buildMenuCard(
                context,
                title: 'suggestions_feedback'.tr(),
                subtitle: 'suggestions_feedback_subtitle'.tr(),
                icon: Icons.feedback_outlined,
                color: Colors.amber,
                onTap: () async {
                  final Uri url = Uri.parse(
                    'https://forms.gle/sRTuce1tD5XhEZFd8',
                  );
                  if (!await launchUrl(url)) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('could_not_open_link'.tr())),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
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
                        SnackBar(content: Text('could_not_open_store'.tr())),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                title: 'share_with_friends'.tr(),
                subtitle: 'share_with_friends_subtitle'.tr(),
                icon: Icons.share_rounded,
                color: Colors.blueAccent,
                onTap: () {
                  Share.share('share_text'.tr(), subject: 'share_subject'.tr());
                },
              ),
              SizedBox(height: MediaQuery.textScalerOf(context).scale(100)),
            ],
          );
        },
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
          SizedBox(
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

    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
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

  String _getLanguageName(String code) {
    switch (code) {
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'ca':
        return 'Català';
      case 'eu':
        return 'Euskara';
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
              _buildLanguageOption(context, dialogContext, 'fr', 'Français'),
              _buildLanguageOption(context, dialogContext, 'ca', 'Català'),
              _buildLanguageOption(context, dialogContext, 'eu', 'Euskara'),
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
      trailing: isSelected ? const Icon(Icons.check, color: Colors.teal) : null,
      onTap: () {
        context.setLocale(Locale(code));
        Navigator.pop(dialogContext);
      },
    );
  }
}
