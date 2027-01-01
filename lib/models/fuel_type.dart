/// Fuel type enum representing different fuel types available at gas stations
library;

import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'country.dart';

enum FuelType {
  gasolina95('fuel_name_gasolina_95', 'Precio Gasolina 95 E5'),
  gasolina98('fuel_name_gasolina_98', 'Precio Gasolina 98 E5'),
  dieselA('fuel_name_diesel_a', 'Precio Gasoleo A'),
  dieselB('fuel_name_diesel_b', 'Precio Gasoleo B'),
  dieselPremium('fuel_name_diesel_premium', 'Precio Gasoleo Premium'),
  glp('fuel_name_glp', 'Precio Gases licuados del petróleo'),
  gnc('fuel_name_gnc', 'Precio Gas Natural Comprimido'),
  gasoilCalefaccio('fuel_name_gasoil_calefaccio', 'Precio Gasoleo Calefaccion');

  final String displayNameKey;
  final String apiField;

  const FuelType(this.displayNameKey, this.apiField);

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

  /// Short official designation shown inside the circular fuel badge, using
  /// EU-style labels such as E85, B7 or GLP.
  String get badge {
    switch (this) {
      case FuelType.gasolina95:
        return '95';
      case FuelType.gasolina98:
        return '98';
      case FuelType.dieselA:
        return 'A';
      case FuelType.dieselB:
        return 'B';
      case FuelType.dieselPremium:
        return 'P';
      case FuelType.glp:
        return 'GLP';
      case FuelType.gnc:
        return 'GNC';
      case FuelType.gasoilCalefaccio:
        return 'C';
    }
  }

  /// Each fuel has its own color instead of shared category colors.
  Color get color {
    switch (this) {
      case FuelType.gasolina95:
        return const Color(0xFF4A90D9);
      case FuelType.gasolina98:
        return const Color(0xFF7E57C2);
      case FuelType.dieselA:
        return const Color(0xFFC49A3C);
      case FuelType.dieselB:
        // Gasóleo B (agrícola) is dyed red in Spain.
        return const Color(0xFFB23A3A);
      case FuelType.dieselPremium:
        return const Color(0xFF7A5C1E);
      case FuelType.glp:
        return const Color(0xFF3E8E7E);
      case FuelType.gnc:
        return const Color(0xFF5EAD7D);
      case FuelType.gasoilCalefaccio:
        return const Color(0xFF8D6E63);
    }
  }
}
