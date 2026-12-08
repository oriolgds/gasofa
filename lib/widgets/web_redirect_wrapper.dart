import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import '../screens/web_redirect_modal.dart';

class WebRedirectWrapper extends StatefulWidget {
  final Widget child;
  const WebRedirectWrapper({super.key, required this.child});

  @override
  State<WebRedirectWrapper> createState() => _WebRedirectWrapperState();
}

class _WebRedirectWrapperState extends State<WebRedirectWrapper> {
  @override
  void initState() {
    super.initState();
    if (kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showWebRedirectModal(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
