import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/announcement.dart';
import '../providers/announcements_provider.dart';
import '../config/design_tokens.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class AnnouncementModal extends StatelessWidget {
  final Announcement announcement;

  const AnnouncementModal({super.key, required this.announcement});

  static void show(BuildContext context, Announcement announcement) {
    showDialog(
      context: context,
      builder: (context) => AnnouncementModal(announcement: announcement),
    ).then((_) {
      if (context.mounted) {
        context.read<AnnouncementsProvider>().markAsSeen(announcement.id);
      }
    });
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.cardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (announcement.imageUrl != null)
            CachedNetworkImage(
              imageUrl: announcement.imageUrl!,
              height: 200,
              fit: BoxFit.cover,
              errorListener: (_) {},
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          Padding(
            padding: AppDesign.cardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (announcement.title != null) ...[
                  Text(
                    announcement.title!,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
                if (announcement.description != null) ...[
                  MarkdownBody(
                    data: announcement.description!,
                    styleSheet: MarkdownStyleSheet(
                      p: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: WrapAlignment.center,
                    ),
                    onTapLink: (text, href, title) {
                      if (href != null) _launchUrl(href);
                    },
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                    if (announcement.link != null) ...[
                      const SizedBox(width: 16),
                      FilledButton(
                        onPressed: () {
                          _launchUrl(announcement.link!);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Read More'),
                      ),
                    ],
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
