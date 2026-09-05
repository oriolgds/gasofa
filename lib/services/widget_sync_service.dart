import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/country.dart';
import '../models/discount_applier.dart';
import '../models/user_discount.dart';
import '../providers/gas_stations_provider.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/adapters/france_adapter.dart';
import '../services/adapters/portugal_adapter.dart';
import '../services/adapters/uk_adapter.dart';
import '../services/adapters/andorra_adapter.dart';

@pragma('vm:entry-point')
Future<void> interactiveCallback(Uri? uri) async {
  if (kIsWeb) return;
  if (uri?.host == 'refresh') {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();

      // Show spinner immediately
      await HomeWidget.saveWidgetData('is_loading', true);
      await HomeWidget.updateWidget(
        name: 'GasofaWidgetProvider',
        iOSName: 'GasofaWidgetProvider',
      );

      await Future(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload(); // Force read from disk in background isolate
        final favoriteIds = prefs.getStringList('favorite_station_ids') ?? [];

        List<GasStation> favorites = [];
        if (favoriteIds.isNotEmpty) {
          final countryCode = prefs.getString('selected_country') ?? 'es';
          final country = Country.values.firstWhere(
            (c) => c.code == countryCode,
            orElse: () => Country.spain,
          );

          List<GasStation> stations;
          switch (country) {
            case Country.france:
              stations = await FranceAdapter().fetchAllStations();
              break;
            case Country.portugal:
              stations = await PortugalAdapter().fetchAllStations();
              break;
            case Country.uk:
              stations = await UkAdapter().fetchAllStations();
              break;
            case Country.andorra:
              stations = await AndorraAdapter().fetchAllStations();
              break;
            case Country.spain:
            default:
              final apiService = ApiService();
              stations = await apiService.fetchAllStations();
              break;
          }

          favorites = stations
              .where((s) => favoriteIds.contains(s.id))
              .toList();
        }

        final fuelTypeStr =
            prefs.getString('selected_fuel_type') ?? FuelType.gasolina95.name;
        final selectedFuelType = FuelType.values.firstWhere(
          (e) => e.name == fuelTypeStr,
          orElse: () => FuelType.gasolina95,
        );

        final dbService = DatabaseService();
        final userDiscounts = await dbService.getUserDiscounts();

        final localizedFuelName =
            await HomeWidget.getWidgetData<String>('fuel_type_name') ?? 'Fuel';

        await WidgetSyncService.syncFavorites(
          favoriteStations: favorites,
          selectedFuelType: selectedFuelType,
          userDiscounts: userDiscounts,
          localizedFuelName: localizedFuelName,
          getCategoryForStation: (station) {
            return PriceCategory.medium;
          },
        );
      }).timeout(const Duration(seconds: 30));
    } catch (e) {
      debugPrint('Background widget refresh error: $e');
      // Reset loading state on error before the finally block handles update
      await HomeWidget.saveWidgetData('is_loading', false);
      await HomeWidget.updateWidget(
        name: 'GasofaWidgetProvider',
        iOSName: 'GasofaWidgetProvider',
      );
    }
  }
}

class WidgetSyncService {
  static const String _androidWidgetName = 'GasofaWidgetProvider';
  static const String _iosWidgetName = 'GasofaWidget';

  /// Serializes top 3 favorites and writes them to SharedPreferences/Widget storage, then requests Widget update
  static Future<void> syncFavorites({
    required List<GasStation> favoriteStations,
    required FuelType selectedFuelType,
    required List<UserDiscount> userDiscounts,
    required String localizedFuelName,
    required PriceCategory Function(GasStation) getCategoryForStation,
  }) async {
    if (kIsWeb) return;
    try {
      // 1. Take all favorites for scrollable view
      final topFavorites = favoriteStations;

      // 2. Build JSON structure
      final List<Map<String, dynamic>> favoritesJson = [];
      for (final station in topFavorites) {
        final double? originalPrice = station.getPrice(selectedFuelType);
        final double? discountedPrice = DiscountApplier.applyDiscounts(
          station,
          originalPrice,
          userDiscounts,
        );

        final double? displayPrice = discountedPrice ?? originalPrice;
        final String formattedPrice = displayPrice != null
            ? displayPrice.toStringAsFixed(3)
            : '-';

        final category = getCategoryForStation(station);

        favoritesJson.add({
          'id': station.id,
          'name': station.name,
          'locality': station.locality.isNotEmpty
              ? station.locality
              : station.province,
          'price': formattedPrice,
          'priceUnit': station.country.priceUnit,
          'priceCategory': category.name,
        });
      }

      final String jsonString = jsonEncode(favoritesJson);

      // 3. Save keys via home_widget
      await HomeWidget.saveWidgetData<String>('favorites_json', jsonString);
      await HomeWidget.saveWidgetData<String>(
        'fuel_type_name',
        localizedFuelName,
      );

      await HomeWidget.saveWidgetData(
        'last_refresh_date',
        DateFormat('dd/MM HH:mm').format(DateTime.now()),
      );
    } catch (e) {
      // Silent error logging to avoid breaking app execution
      debugPrint('Error syncing favorites widget: $e');
    } finally {
      try {
        await HomeWidget.saveWidgetData('is_loading', false);
        await HomeWidget.updateWidget(
          name: _androidWidgetName,
          androidName: _androidWidgetName,
          iOSName: _iosWidgetName,
        );
      } catch (e) {
        debugPrint('Error updating widget view: $e');
      }
    }
  }
}
