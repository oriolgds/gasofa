import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/design_tokens.dart';
import '../providers/gas_stations_provider.dart';
import '../services/database_service.dart';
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
                          onPressed: () =>
                              _launchUrl('https://github.com/oriolgds/gasofa'),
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
