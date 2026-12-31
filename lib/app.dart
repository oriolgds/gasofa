/// App widget with Material 3 theming and onboarding flow.
library;

import 'package:material_ui/material_ui.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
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
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return MaterialApp(
          navigatorObservers: [
            FirebaseAnalyticsObserver(analytics: AnalyticsService.analytics),
          ],
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            ...context.localizationDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          title: 'GASOFA',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: GasofaTheme.light(dynamicColorScheme: lightDynamic),
          darkTheme: GasofaTheme.dark(dynamicColorScheme: darkDynamic),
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
      },
    );
  }
}
