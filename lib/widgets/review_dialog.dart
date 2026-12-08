import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class ReviewDialog extends StatefulWidget {
  final VoidCallback onPositiveResponse;
  final VoidCallback onNegativeResponse;
  final VoidCallback onLater;
  final VoidCallback onNever;

  const ReviewDialog({
    super.key,
    required this.onPositiveResponse,
    required this.onNegativeResponse,
    required this.onLater,
    required this.onNever,
  });

  @override
  State<ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<ReviewDialog> {
  bool _askedInitialQuestion = false;

  void _handlePositiveResponse() {
    setState(() {
      _askedInitialQuestion = true;
    });
    // Add small delay before requesting native review so the dialog closes properly
    Future.delayed(
      const Duration(milliseconds: 300),
      widget.onPositiveResponse,
    );
  }

  Future<void> _handleNegativeResponse() async {
    widget.onNegativeResponse();
    final Uri url = Uri.parse('https://forms.gle/sRTuce1tD5XhEZFd8');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(24),
      title: Row(
        children: [
          Icon(Icons.favorite, color: Colors.redAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'do_you_like_gasofa'.tr(),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'review_dialog_description'.tr(),
            style: TextStyle(
              fontSize: 15,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          if (!_askedInitialQuestion) ...[
            ElevatedButton(
              onPressed: _handlePositiveResponse,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'yes_i_like_it'.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _handleNegativeResponse,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Text(
                'could_be_better'.tr(),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ),
          ] else ...[
            // This case won't be seen much as we pop immediately, but just in case
            const Center(child: CircularProgressIndicator()),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: widget.onNever,
                child: Text(
                  'never'.tr(),
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onLater,
                child: Text(
                  'later'.tr(),
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
