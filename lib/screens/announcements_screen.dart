import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/announcements_provider.dart';
import '../models/announcement.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:home_widget/home_widget.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementsProvider>().markAllAsSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('announcements'.tr()),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<AnnouncementsProvider>().refresh();
          if (context.mounted) {
            context.read<AnnouncementsProvider>().markAllAsSeen();
          }
        },
        child: Consumer<AnnouncementsProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return _buildShimmerLoading(context);
            }

            final announcements = provider.announcements;
            if (announcements.isEmpty) {
              return _buildEmptyState(context);
            }

            return _buildResponsiveContent(context, announcements);
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[850]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[800]! : Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return Container(
            height: 260,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withAlpha(120),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 64,
                      color: theme.colorScheme.primary.withAlpha(180),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'no_announcements'.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'announcements_subtitle'.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveContent(
    BuildContext context,
    List<Announcement> items,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        // Intelligently choose columns based on width (1 for mobile, 2 for large phones/small tablet, 3 for large tablets)
        final int columns = maxWidth > 900 ? 3 : (maxWidth > 600 ? 2 : 1);

        if (columns == 1) {
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) =>
                _AnnouncementCard(announcement: items[index]),
          );
        }

        // Distribute items sequentially across column arrays to form dynamic Masonry behavior natively
        final List<List<Announcement>> bucketedItems = List.generate(
          columns,
          (_) => [],
        );
        for (int i = 0; i < items.length; i++) {
          bucketedItems[i % columns].add(items[i]);
        }

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(columns, (colIndex) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: bucketedItems[colIndex].map((announcement) {
                      return _AnnouncementCard(announcement: announcement);
                    }).toList(),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;

  const _AnnouncementCard({required this.announcement});

  Future<void> _launchUrl(BuildContext context, String url) async {
    if (url == 'gasofa://add_widget') {
      try {
        if (!kIsWeb) {
          await HomeWidget.requestPinWidget(
            name: 'GasofaWidgetProvider',
            androidName: 'GasofaWidgetProvider',
          );
        }
      } catch (e) {
        debugPrint('Error pinning widget: $e');
      }
      return;
    }

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (announcement.imageUrl != null)
            CachedNetworkImage(
              imageUrl: announcement.imageUrl!,
              height: 180,
              fit: BoxFit.cover,
              errorListener: (_) {},
              placeholder: (context, url) => Container(
                height: 180,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                height: 180,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.image_not_supported, size: 48),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (announcement.title != null) ...[
                  Text(
                    announcement.title!,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (announcement.description != null) ...[
                  MarkdownBody(
                    data: announcement.description!,
                    styleSheet: MarkdownStyleSheet(
                      p: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTapLink: (text, href, title) {
                      if (href != null) _launchUrl(context, href);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat.yMMMd(
                        context.locale.languageCode,
                      ).format(announcement.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    if (announcement.link != null)
                      TextButton(
                        onPressed: () =>
                            _launchUrl(context, announcement.link!),
                        child: Text(
                          announcement.link == 'gasofa://add_widget'
                              ? 'Añadir Widget'
                              : 'read_more'.tr(),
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
