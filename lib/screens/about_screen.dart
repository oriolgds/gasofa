import '../services/database_service.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/update_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/gas_stations_provider.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: Text('about'.tr()),
        backgroundColor: theme.brightness == Brightness.dark
            ? null
            : theme.colorScheme.primary,
        foregroundColor: theme.brightness == Brightness.dark
            ? null
            : Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Logo and Name
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // Assuming logo is available as asset, otherwise using icon
                      Container(
                        width: 100,
                        height: 100,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(26),
                              blurRadius: 10,
                            ),
                          ],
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
                          color: theme.colorScheme.primary,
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
                      const SizedBox(height: 16),
                      const _UpdateCard(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),

                _buildSectionTitle(theme, 'legal_notice_data_source'.tr()),
                const SizedBox(height: 16),

                _buildInfoCard(
                  theme,
                  children: [
                    Text(
                      'disclaimer'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('disclaimer_text'.tr()),
                    const Divider(height: 24),
                    Text(
                      'info_source'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('info_source_text'.tr()),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () =>
                          _launchUrl('https://geoportalgasolineras.es/'),
                      child: Text(
                        'https://geoportalgasolineras.es/',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'app_limitation_text'.tr(),
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
                _buildSectionTitle(theme, 'developer'.tr()),
                const SizedBox(height: 16),

                _buildInfoCard(
                  theme,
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
                      title: const Text('Oriol Giner'),
                      subtitle: Text('full_stack_developer'.tr()),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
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

                const SizedBox(height: 32),
                _buildSectionTitle(theme, 'data_management'.tr()),
                const SizedBox(height: 16),
                _buildInfoCard(theme, children: const [_DeleteCacheButton()]),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme, {required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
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
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Text('cache_deleted'.tr()),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!_isDeleting)
              BoxShadow(
                color: theme.colorScheme.error.withValues(
                  alpha: isDark ? 0.05 : 0.1,
                ),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: FilledButton.icon(
          onPressed: _isDeleting ? null : _handleDelete,
          icon: _isDeleting
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.error,
                  ),
                )
              : Icon(
                  Icons.delete_sweep_rounded,
                  color: theme.colorScheme.error,
                  size: 22,
                ),
          label: Text(
            'delete_all_cache'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: theme.colorScheme.error,
              letterSpacing: 0.2,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error.withValues(
              alpha: isDark ? 0.15 : 0.08,
            ),
            foregroundColor: theme.colorScheme.error,
            disabledBackgroundColor: theme.colorScheme.error.withValues(
              alpha: 0.05,
            ),
            padding: const EdgeInsets.symmetric(vertical: 20),
            side: BorderSide(
              color: theme.colorScheme.error.withValues(
                alpha: isDark ? 0.3 : 0.15,
              ),
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 0,
            splashFactory: InkSparkle.splashFactory,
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
      cardColor = Colors.green.withAlpha(20);
      iconColor = Colors.green;
      textColor = theme.colorScheme.onSurface;
      icon = Icon(Icons.check_circle_rounded, color: iconColor, size: 28);
      title = 'up_to_date'.tr();
      subtitle = 'latest_version_installed'.tr();
    } else if (updateService.updateAvailable) {
      cardColor = theme.colorScheme.primaryContainer.withAlpha(50);
      iconColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onSurface;
      icon = Icon(Icons.system_update_rounded, color: iconColor, size: 28);
      title = 'update_available'.tr();
      subtitle = 'download_latest_version'.tr();
      actionButton = FilledButton.icon(
        onPressed: () {
          updateService.startFlexibleUpdate();
        },
        icon: const Icon(Icons.download_rounded),
        label: Text('update_now_action'.tr()),
        style: FilledButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
      );
    } else {
      cardColor = theme.colorScheme.surface;
      iconColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onSurface;
      icon = Icon(Icons.update_rounded, color: iconColor, size: 28);
      title = 'check_updates'.tr();
      subtitle = 'keep_app_updated'.tr();
      actionButton = OutlinedButton.icon(
        onPressed: () => _checkUpdate(updateService),
        icon: const Icon(Icons.search_rounded),
        label: Text('check_now'.tr()),
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.primary,
          side: BorderSide(color: theme.colorScheme.primary.withAlpha(100)),
        ),
      );
    }

    return ScaleTransition(
      scale: _isChecking ? _scaleAnimation : const AlwaysStoppedAnimation(1.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.fastOutSlowIn,
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isUpToDate == true
                ? Colors.green.withAlpha(100)
                : theme.colorScheme.outlineVariant.withAlpha(100),
          ),
          boxShadow: [
            BoxShadow(
              color: _isChecking
                  ? theme.colorScheme.primary.withAlpha(40)
                  : Colors.black.withAlpha(
                      theme.brightness == Brightness.dark ? 20 : 10,
                    ),
              blurRadius: _isChecking ? 24 : 15,
              spreadRadius: _isChecking ? 2 : 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(26),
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
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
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
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 13,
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
