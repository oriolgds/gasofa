import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'app.dart';
import 'providers/gas_stations_provider.dart';
import 'providers/discounts_provider.dart';
import 'providers/user_discounts_provider.dart';
import 'services/preferences_service.dart';
import 'services/update_service.dart';
import 'providers/eu_stats_provider.dart';
import 'providers/tutorial_provider.dart';
import 'providers/announcements_provider.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // 1. Inicializar Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Pass unexpected errors to Firebase (Crashlytics) only in release mode
  if (!kIsWeb) {
    if (kDebugMode) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } else {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

      bool isIgnoredError(dynamic error) {
        final errorStr = error.toString();
        return errorStr.contains('SocketException') ||
            errorStr.contains('ClientException') ||
            errorStr.contains('HandshakeException') ||
            errorStr.contains('TlsException') ||
            errorStr.contains('MdbxError (11)');
      }

      FlutterError.onError = (details) {
        if (!isIgnoredError(details.exception)) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        }
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        if (!isIgnoredError(error)) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        }
        return true;
      };
    }
  }
  // Pre-load preferences
  final prefs = await PreferencesService.getInstance();

  await dotenv.load(fileName: ".env");

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('es'),
        Locale('en'),
        Locale('pt'),
        Locale('it'),
        Locale('fr'),
        Locale('ca'),
        Locale('eu'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('es'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserDiscountsProvider()),
          ChangeNotifierProxyProvider<UserDiscountsProvider, GasStationsProvider>(
            create: (_) => GasStationsProvider(),
            update: (_, userDiscountsProvider, gasStationsProvider) {
              gasStationsProvider?.updateUserDiscounts(userDiscountsProvider.discounts);
              return gasStationsProvider!;
            },
          ),
          ChangeNotifierProvider(create: (_) => DiscountsProvider()),

          ChangeNotifierProvider(create: (_) => UpdateService()),
          ChangeNotifierProvider(create: (_) => EuStatsProvider()),
          ChangeNotifierProvider(create: (_) => TutorialProvider()),
          ChangeNotifierProvider(create: (_) => AnnouncementsProvider(prefs)),
        ],
        child: GasofaApp(isFirstLaunch: prefs.isFirstLaunch),
      ),
    ),
  );
}
