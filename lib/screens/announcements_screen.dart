import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/design_tokens.dart';
import '../models/announcement.dart';
import '../providers/announcements_provider.dart';
import '../widgets/app_ui.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  bool _showOlderAnnouncements = false;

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

    return AppScreen(
      title: 'announcements'.tr(),
      body: RefreshIndicator(
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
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

            final recentAnnouncements = provider.recentAnnouncements;
            final olderAnnouncements = provider.olderAnnouncements;
            if (recentAnnouncements.isEmpty && olderAnnouncements.isEmpty) {
              return _buildEmptyState(context);
            }

            return _buildResponsiveContent(
              context,
              recentAnnouncements,
              olderAnnouncements,
            );
          },
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final theme = Theme.of(context);

    return Shimmer.fromColors(
      baseColor: theme.colorScheme.surfaceContainerHigh,
      highlightColor: theme.colorScheme.surfaceContainerLow,
      child: ListView.builder(
        padding: AppDesign.screenPaddingInsets,
        itemCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return Container(
            height: 260,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: AppDesign.rounded(AppDesign.cardRadius),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: EmptyState(
            icon: Icons.notifications_none_rounded,
            title: 'no_announcements'.tr(),
            message: 'announcements_subtitle'.tr(),
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveContent(
    BuildContext context,
    List<Announcement> recentItems,
    List<Announcement> olderItems,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        // Intelligently choose columns based on width (1 for mobile, 2 for large phones/small tablet, 3 for large tablets)
        final int columns = maxWidth > 900 ? 3 : (maxWidth > 600 ? 2 : 1);

        final content = <Widget>[
          if (recentItems.isEmpty) _buildNoNewAnnouncements(context),
          if (recentItems.isNotEmpty)
            _buildAnnouncementItems(recentItems, columns),
          if (olderItems.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildOlderAnnouncementsButton(),
            if (_showOlderAnnouncements) ...[
              const SizedBox(height: 16),
              SectionHeader(
                title: 'older_announcements'.tr(),
                padding: EdgeInsets.zero,
              ),
              _buildAnnouncementItems(olderItems, columns),
            ],
          ],
        ];

        if (columns == 1) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppDesign.screenPaddingInsets,
            children: content,
          );
        }

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(AppDesign.screenPadding / 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: content,
          ),
        );
      },
    );
  }

  Widget _buildAnnouncementItems(List<Announcement> items, int columns) {
    if (columns == 1) {
      return Column(
        children: items
            .map(
              (announcement) => _AnnouncementCard(announcement: announcement),
            )
            .toList(),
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

    return Row(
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
    );
  }

  Widget _buildNoNewAnnouncements(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        'no_new_announcements'.tr(),
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildOlderAnnouncementsButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _showOlderAnnouncements = !_showOlderAnnouncements;
            });
          },
          icon: Icon(
            _showOlderAnnouncements ? Icons.expand_less : Icons.expand_more,
          ),
          label: Text(
            _showOlderAnnouncements
                ? 'hide_older_announcements'.tr()
                : 'show_older_announcements'.tr(),
          ),
        ),
      ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: AppDesign.rounded(AppDesign.cardRadius),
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
                    child: Icon(
                      Icons.image_not_supported,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Padding(
                padding: AppDesign.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (announcement.title != null) ...[
                      Text(
                        announcement.title!,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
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
                          a: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        onTapLink: (text, href, title) {
                          if (href != null) _launchUrl(context, href);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          DateFormat.yMMMd(
                            context.locale.languageCode,
                          ).format(announcement.createdAt),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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
        ),
      ),
    );
  }
}
