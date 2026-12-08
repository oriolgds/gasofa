import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class WebRedirectModal extends StatelessWidget {
  const WebRedirectModal({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text('web_redirect_title'.tr()),
        content: Text('web_redirect_message'.tr()),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final url = Uri.parse(
                'https://play.google.com/store/apps/details?id=com.oriolgds.gasofa',
              );
              final launched = await launchUrl(
                url,
                mode: LaunchMode.externalApplication,
              );
              if (!launched && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('web_redirect_message'.tr())),
                );
              }
            },
            child: Text('web_redirect_button'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('web_use_web_version'.tr()),
          ),
        ],
      ),
    );
  }
}

void showWebRedirectModal(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const WebRedirectModal(),
  );
}
