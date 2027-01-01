import 'dart:io';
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
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:home_widget/home_widget.dart';
import 'services/widget_sync_service.dart';

void main() async {
  if (!kIsWeb) {
    HttpOverrides.global = GlobalHttpOverrides();
  }
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    HomeWidget.registerInteractivityCallback(interactiveCallback);
  }
  await EasyLocalization.ensureInitialized();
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
