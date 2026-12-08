/// App widget with pastel theme and onboarding flow
library;

import 'package:material_ui/material_ui.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:easy_localization/easy_localization.dart';
import 'config/theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell.dart';
import 'widgets/web_redirect_wrapper.dart';
import 'services/analytics_service.dart';

class GasofaApp extends StatefulWidget {
  final bool isFirstLaunch;

  const GasofaApp({super.key, required this.isFirstLaunch});

  @override
  State<GasofaApp> createState() => _GasofaAppState();
}

class _GasofaAppState extends State<GasofaApp> {
  late bool _showOnboarding;

  @override
  void initState() {
    super.initState();
    _showOnboarding = widget.isFirstLaunch;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: AnalyticsService.analytics),
      ],
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      title: 'GASOFA',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: GasofaTheme.lightTheme,
      darkTheme: GasofaTheme.darkTheme,
      home: WebRedirectWrapper(
        child: _showOnboarding
            ? OnboardingScreen(
                onComplete: () {
                  setState(() => _showOnboarding = false);
                },
              )
            : const MainShell(),
      ),
    );
  }
}
