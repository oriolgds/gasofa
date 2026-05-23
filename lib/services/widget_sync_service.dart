import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import '../models/gas_station.dart';
import '../models/fuel_type.dart';
import '../models/discount_applier.dart';
import '../models/user_discount.dart';
import '../providers/gas_stations_provider.dart';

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
            ? '${displayPrice.toStringAsFixed(3)}'
            : '-';

        final category = getCategoryForStation(station);

        favoritesJson.add({
          'name': station.name,
          'locality': station.locality.isNotEmpty ? station.locality : station.province,
          'price': formattedPrice,
          'priceUnit': station.country.priceUnit,
          'priceCategory': category.name,
        });
      }

      final String jsonString = jsonEncode(favoritesJson);

      // 3. Save keys via home_widget
      await HomeWidget.saveWidgetData<String>('favorites_json', jsonString);
      await HomeWidget.saveWidgetData<String>('fuel_type_name', localizedFuelName);

      // 4. Signal OS widget subsystem to refresh layout
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        androidName: _androidWidgetName,
        iOSName: _iosWidgetName,
      );
    } catch (e) {
      // Silent error logging to avoid breaking app execution
      print('Error syncing favorites widget: $e');
    }
  }
}
