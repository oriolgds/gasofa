import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/design_tokens.dart';
import '../providers/gas_stations_provider.dart';
import '../services/database_service.dart';
import '../services/update_service.dart';
import '../widgets/app_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    )) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScreen(
      title: 'about'.tr(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: AppDesign.screenPaddingInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 112,
                        height: 112,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Image.asset(
                          'assets/icon/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'GASOFA',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      FutureBuilder<PackageInfo>(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Text(
                              'version_build'.tr(
                                args: [
                                  snapshot.data!.version,
                                  snapshot.data!.buildNumber,
                                ],
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      const SizedBox(height: AppDesign.sectionSpacing),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _launchUrl(
                            'https://github.com/oriolgds/gasofa',
                          ),
                          icon: const Icon(Icons.code_rounded),
                          label: Text('view_source_code'.tr()),
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            textStyle: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppDesign.rounded(
                                AppDesign.controlRadius,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (UpdateService.isSupported) ...[
                        const SizedBox(height: AppDesign.sectionSpacing),
                        const _UpdateCard(),
                        const SizedBox(height: AppDesign.sectionSpacing),
                      ],
                    ],
                  ),
                ),
                SectionHeader(
                  title: 'legal_notice_data_source'.tr(),
                  padding: const EdgeInsets.only(bottom: 12),
                ),
                _buildInfoCard(
                  children: [
                    Text(
                      'disclaimer'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'disclaimer_text'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Divider(height: 24),
                    Text(
                      'info_source'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'info_source_text'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () =>
                          _launchUrl('https://geoportalgasolineras.es/'),
                      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'https://geoportalgasolineras.es/',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'app_limitation_text'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDesign.sectionSpacing),
                SectionHeader(
                  title: 'developer'.tr(),
                  padding: const EdgeInsets.only(bottom: 12),
                ),
                _buildInfoCard(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        child: Text(
                          'OG',
                          style: TextStyle(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                      title: Text(
                        'Oriol Giner',
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        'full_stack_developer'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                    _buildLinkRow(
                      theme,
                      Icons.email,
                      'appgasofa@gmail.com',
                      'mailto:appgasofa@gmail.com',
                    ),
                    const SizedBox(height: 12),
                    _buildLinkRow(
                      theme,
                      Icons.link,
                      'LinkedIn',
                      'https://www.linkedin.com/in/oriol-giner/',
                    ),
                    const SizedBox(height: 12),
                    _buildLinkRow(
                      theme,
                      Icons.language,
                      'Portfolio',
                      'https://oriol.is-a.dev/',
                    ),
                  ],
                ),
                const SizedBox(height: AppDesign.sectionSpacing),
                SectionHeader(
                  title: 'data_management'.tr(),
                  padding: const EdgeInsets.only(bottom: 12),
                ),
                _buildInfoCard(children: const [_DeleteCacheButton()]),
                const SizedBox(height: AppDesign.sectionSpacing * 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: AppDesign.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _buildLinkRow(
    ThemeData theme,
    IconData icon,
    String label,
    String url,
  ) {
    return InkWell(
      onTap: () => _launchUrl(url),
      borderRadius: AppDesign.rounded(AppDesign.controlRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteCacheButton extends StatefulWidget {
  const _DeleteCacheButton();

  @override
  State<_DeleteCacheButton> createState() => _DeleteCacheButtonState();
}

class _DeleteCacheButtonState extends State<_DeleteCacheButton>
    with SingleTickerProviderStateMixin {
  bool _isDeleting = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleDelete() async {
    setState(() => _isDeleting = true);
    await _animationController.forward();

    final dbService = DatabaseService();
    await dbService.clearAll();

    // Add a slight delay for better UX
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      // Trigger a re-fetch of the stations since the cache was deleted
      context.read<GasStationsProvider>().fetchStations();

      setState(() => _isDeleting = false);
      await _animationController.reverse();

      if (mounted) {
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.onPrimary,
                ),
                const SizedBox(width: 12),
                Text('cache_deleted'.tr()),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            ),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            backgroundColor: theme.colorScheme.primary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _isDeleting ? null : _handleDelete,
          icon: _isDeleting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                )
              : Icon(
                  Icons.delete_sweep_rounded,
                  color: theme.colorScheme.onErrorContainer,
                  size: 22,
                ),
          label: Text(
            'delete_all_cache'.tr(),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.errorContainer,
            foregroundColor: theme.colorScheme.onErrorContainer,
            disabledBackgroundColor: theme.colorScheme.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(vertical: 20),
            side: BorderSide(
              color: theme.colorScheme.error.withValues(alpha: 0.3),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: AppDesign.rounded(AppDesign.controlRadius),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}

class _UpdateCard extends StatefulWidget {
  const _UpdateCard();

  @override
  State<_UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<_UpdateCard>
    with TickerProviderStateMixin {
  bool _isChecking = false;
  bool? _isUpToDate;

  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkUpdate(UpdateService updateService) async {
    setState(() {
      _isChecking = true;
      _isUpToDate = null;
    });

    _rotationController.repeat();
    _pulseController.repeat(reverse: true);

    // Minimum delay for UI polish
    final minDelay = Future.delayed(const Duration(milliseconds: 2000));
    await Future.wait([updateService.checkForUpdate(), minDelay]);

    if (!mounted) return;

    _rotationController.stop();
    _pulseController.stop();
    _pulseController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );

    setState(() {
      _isChecking = false;
      _isUpToDate = !updateService.updateAvailable;
    });

    // Revert visual state after 4 seconds if it was up to date
    if (_isUpToDate == true) {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _isUpToDate = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updateService = context.watch<UpdateService>();

    Color cardColor;
    Color iconColor;
    Color textColor;
    Widget icon;
    String title;
    String subtitle;
    Widget? actionButton;

    if (_isChecking) {
      cardColor = theme.colorScheme.surfaceContainerHighest;
      iconColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onSurface;
      icon = RotationTransition(
        turns: _rotationController,
        child: Icon(Icons.sync_rounded, color: iconColor, size: 28),
      );
      title = 'checking_updates'.tr();
      subtitle = 'checking_latest_version'.tr();
    } else if (_isUpToDate == true) {
      cardColor = theme.colorScheme.secondaryContainer;
      iconColor = theme.colorScheme.onSecondaryContainer;
      textColor = theme.colorScheme.onSecondaryContainer;
      icon = Icon(Icons.check_circle_rounded, color: iconColor, size: 28);
      title = 'up_to_date'.tr();
      subtitle = 'latest_version_installed'.tr();
    } else if (updateService.updateAvailable) {
      cardColor = theme.colorScheme.primaryContainer;
      iconColor = theme.colorScheme.onPrimaryContainer;
      textColor = theme.colorScheme.onPrimaryContainer;
      icon = Icon(Icons.system_update_rounded, color: iconColor, size: 28);
      title = 'update_available'.tr();
      subtitle = 'download_latest_version'.tr();
      actionButton = FilledButton.icon(
        onPressed: () {
          updateService.startFlexibleUpdate();
        },
        icon: const Icon(Icons.download_rounded),
        label: Text('update_now_action'.tr()),
      );
    } else {
      cardColor = theme.colorScheme.surfaceContainerLow;
      iconColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onSurface;
      icon = Icon(Icons.update_rounded, color: iconColor, size: 28);
      title = 'check_updates'.tr();
      subtitle = 'keep_app_updated'.tr();
      actionButton = OutlinedButton.icon(
        onPressed: () => _checkUpdate(updateService),
        icon: const Icon(Icons.search_rounded),
        label: Text('check_now'.tr()),
      );
    }

    return ScaleTransition(
      scale: _isChecking ? _scaleAnimation : const AlwaysStoppedAnimation(1.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.fastOutSlowIn,
        width: double.infinity,
        padding: AppDesign.cardPadding,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
          border: Border.all(
            color: _isUpToDate == true
                ? theme.colorScheme.secondary
                : theme.colorScheme.outlineVariant,
          ),
          boxShadow: _isChecking
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.16),
                    blurRadius: 24,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: SizedBox(key: ValueKey(title), child: icon),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.0, 0.2),
                              end: Offset.zero,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          title,
                          key: ValueKey(title),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.0, 0.2),
                              end: Offset.zero,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          subtitle,
                          key: ValueKey(subtitle),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: textColor.withValues(alpha: 0.75),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 500),
              curve: Curves.fastOutSlowIn,
              alignment: Alignment.topCenter,
              child: actionButton != null
                  ? Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: AnimatedOpacity(
                        opacity: 1.0,
                        duration: const Duration(milliseconds: 500),
                        child: SizedBox(
                          width: double.infinity,
                          child: actionButton,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
