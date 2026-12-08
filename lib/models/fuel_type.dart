/// Fuel type enum representing different fuel types available at gas stations
library;

import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'country.dart';

enum FuelType {
  gasolina95(
    'fuel_name_gasolina_95',
    Icons.local_gas_station,
    'Precio Gasolina 95 E5',
  ),
  gasolina98(
    'fuel_name_gasolina_98',
    Icons.local_gas_station,
    'Precio Gasolina 98 E5',
  ),
  dieselA('fuel_name_diesel_a', Icons.oil_barrel, 'Precio Gasoleo A'),
  dieselB('fuel_name_diesel_b', Icons.oil_barrel, 'Precio Gasoleo B'),
  dieselPremium(
    'fuel_name_diesel_premium',
    Icons.oil_barrel,
    'Precio Gasoleo Premium',
  ),
  glp(
    'fuel_name_glp',
    Icons.propane_tank,
    'Precio Gases licuados del petróleo',
  ),
  gnc('fuel_name_gnc', Icons.air, 'Precio Gas Natural Comprimido'),
  gasoilCalefaccio(
    'fuel_name_gasoil_calefaccio',
    Icons.local_fire_department,
    'Precio Gasoleo Calefaccion',
  );

  final String displayNameKey;
  final IconData icon;
  final String apiField;

  const FuelType(this.displayNameKey, this.icon, this.apiField);

  String get localizedName => displayNameKey.tr();

  String getLocalizedName(Country? country) {
    if (country == Country.uk) {
      switch (this) {
        case FuelType.gasolina95:
          return 'Petrol (E10)';
        case FuelType.gasolina98:
          return 'Super (E5)';
        case FuelType.dieselA:
          return 'Diesel (B7)';
        case FuelType.dieselPremium:
          return 'Premium Diesel';
        default:
          return localizedName;
      }
    }
    return localizedName;
  }

  Color get color {
    switch (this) {
      case FuelType.gasolina95:
      case FuelType.gasolina98:
        return const Color(0xFF5B8FC9);
      case FuelType.dieselA:
      case FuelType.dieselB:
      case FuelType.dieselPremium:
      case FuelType.gasoilCalefaccio:
        return const Color(0xFFC49A3C);
      case FuelType.glp:
      case FuelType.gnc:
        return const Color(0xFF5EAD7D);
    }
  }
}
