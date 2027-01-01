import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/design_tokens.dart';
import '../widgets/app_ui.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  static const String _donationUrl = 'https://buymeacoffee.com/gasofa';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScreen(
      title: tr('donation_screen_title'),
      backgroundColor: theme.colorScheme.surface,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.errorContainer,
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    color: theme.colorScheme.onErrorContainer,
                    size: 72,
                  ),
                ),
              ),
            ),
            SectionHeader(
              title: tr('donation_why_title'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            ),
            Padding(
              padding: AppDesign.sectionPadding,
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: AppDesign.rounded(
                          AppDesign.controlRadius,
                        ),
                      ),
                      child: Icon(
                        Icons.dns_rounded,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        tr('donation_why_text'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: AppDesign.sectionPadding,
              child: FilledButton.icon(
                onPressed: () => _openDonationPage(context),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(tr('donations')),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Future<void> _openDonationPage(BuildContext context) async {
    final launched = await launchUrl(
      Uri.parse(_donationUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('could_not_open_link'.tr())));
    }
  }
}
