/// A hub screen for secondary navigation items
library;

import 'package:flutter/material.dart';
import 'about_screen.dart';
import 'discounts_screen.dart';
import 'package:provider/provider.dart';
import '../services/update_service.dart';
import 'eu_stats_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class MoreMenuScreen extends StatelessWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Más Opciones'),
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
                title: 'Planes de Descuento',
                subtitle: 'Ofertas y descuentos oficiales en carburantes',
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
                title: 'Estadísticas y Datos (UE)',
                subtitle: 'Precios en Europa',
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
                title: 'Acerca de GASOFA',
                subtitle: 'Información de la aplicación y aviso legal',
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
                'COMUNIDAD Y APOYO',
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
                title: 'Sugerencias y Feedback',
                subtitle: 'Ayúdanos a mejorar GASOFA',
                icon: Icons.feedback_outlined,
                color: Colors.amber,
                onTap: () async {
                  final Uri url = Uri.parse(
                    'https://forms.gle/sRTuce1tD5XhEZFd8',
                  );
                  if (!await launchUrl(url)) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No se pudo abrir el enlace'),
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                title: 'Valorar Aplicación',
                subtitle: 'Danos 5 estrellas en Google Play',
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
                        const SnackBar(
                          content: Text('No se pudo abrir la tienda'),
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 16),
              _buildMenuCard(
                context,
                title: 'Compartir con amigos',
                subtitle: 'Recomienda GASOFA a tus conocidos',
                icon: Icons.share_rounded,
                color: Colors.blueAccent,
                onTap: () {
                  Share.share(
                    '¡Mira esta app para ahorrar en gasolina! ⛽️\n\nhttps://play.google.com/store/apps/details?id=com.oriolgds.gasofa',
                    subject: 'Descarga GASOFA',
                  );
                },
              ),
              const SizedBox(height: 100),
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Actualización disponible',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Hay una nueva versión de GASOFA lista para ti.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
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
              child: const Text(
                'ACTUALIZAR AHORA',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isEnabled = onTap != null;

    return InkWell(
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
}
