import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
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
import 'providers/purchase_provider.dart';
import 'providers/route_provider.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:home_widget/home_widget.dart';
import 'services/widget_sync_service.dart';
import 'services/analytics_service.dart';

void main() async {
  if (!kIsWeb) {
    HttpOverrides.global = GlobalHttpOverrides();
  }
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    HomeWidget.registerInteractivityCallback(interactiveCallback);
  }
  await EasyLocalization.ensureInitialized();
  // 1. Inicializar Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AnalyticsService.init();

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
          FirebaseCrashlytics.instance.setCustomKey(
            'error_type',
            'FlutterError',
          );
          FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        }
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        if (!isIgnoredError(error)) {
          FirebaseCrashlytics.instance.setCustomKey(
            'error_type',
            'PlatformError',
          );
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        }
        return true;
      };
    }
  }
  // Pre-load preferences
  final prefs = await PreferencesService.getInstance();
  prefs.isFirstSession = prefs.isFirstLaunch;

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
        Locale('gl'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('es'),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserDiscountsProvider()),
          ChangeNotifierProxyProvider<
            UserDiscountsProvider,
            GasStationsProvider
          >(
            create: (_) => GasStationsProvider(),
            update: (_, userDiscountsProvider, gasStationsProvider) {
              gasStationsProvider?.updateUserDiscounts(
                userDiscountsProvider.discounts,
              );
              return gasStationsProvider!;
            },
          ),
          ChangeNotifierProvider(create: (_) => DiscountsProvider()),

          ChangeNotifierProvider(create: (_) => UpdateService()),
          ChangeNotifierProvider(create: (_) => EuStatsProvider()),
          ChangeNotifierProvider(create: (_) => TutorialProvider()),
          ChangeNotifierProvider(create: (_) => AnnouncementsProvider(prefs)),
          ChangeNotifierProvider(create: (_) => PurchaseProvider()),
          ChangeNotifierProxyProvider<UserDiscountsProvider, RouteProvider>(
            create: (_) => RouteProvider(),
            update: (_, userDiscountsProvider, routeProvider) {
              routeProvider?.updateUserDiscounts(
                userDiscountsProvider.discounts,
              );
              return routeProvider!;
            },
          ),
        ],
        child: GasofaApp(isFirstLaunch: prefs.isFirstLaunch),
      ),
    ),
  );
}

class GlobalHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) {
        // Whitelist Spanish government domains that often have root CA issues in Flutter
        return host == 'geoportalgasolineras.es' ||
            host.contains('minetur.gob.es') ||
            host.contains('serviciosmin.gob.es');
      };
  }
}
