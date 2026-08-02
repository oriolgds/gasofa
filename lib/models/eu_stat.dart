import 'package:isar_plus/isar_plus.dart';
import 'fast_hash.dart';

part 'eu_stat.g.dart';

@collection
class EuStat {
  int id = 0;

  @Index()
  final String countryName;

  final double gasoline95Price; // Price per liter in EUR
  final double dieselPrice; // Price per liter in EUR
  @Index(composite: ['countryName'])
  final bool hasTaxes;
  final String reportDate;

  EuStat({
    required this.countryName,
    required this.gasoline95Price,
    required this.dieselPrice,
    this.hasTaxes = false,
    this.reportDate = '',
    int id = 0,
  }) {
    this.id = id != 0 ? id : fastHash('${countryName}_$hasTaxes');
  }

  // Helper mapping for flags
  String get flagEmoji {
    return _countryFlags[countryName] ?? '🇪🇺';
  }

  // Translates country name to Spanish
  String get localizedName {
    return _countryNamesSpanish[countryName] ?? countryName;
  }

  // Calculates the percentage of taxes in the given fuel price
  // The current object must be the one with taxes, and taxFreeStat the one without
  double getTaxPercentage(EuStat taxFreeStat, {required bool isGasoline}) {
    if (!hasTaxes || taxFreeStat.hasTaxes) return 0.0;

    final finalPrice = isGasoline ? gasoline95Price : dieselPrice;
    final netPrice = isGasoline
        ? taxFreeStat.gasoline95Price
        : taxFreeStat.dieselPrice;

    if (finalPrice <= 0 || netPrice <= 0 || finalPrice < netPrice) return 0.0;

    final taxAmount = finalPrice - netPrice;
    return (taxAmount / finalPrice) * 100;
  }

  static const Map<String, String> _countryFlags = {
    'Austria': '🇦🇹',
    'Belgium': '🇧🇪',
    'Bulgaria': '🇧🇬',
    'Croatia': '🇭🇷',
    'Cyprus': '🇨🇾',
    'Czechia': '🇨🇿',
    'Denmark': '🇩🇰',
    'Estonia': '🇪🇪',
    'Finland': '🇫🇮',
    'France': '🇫🇷',
    'Germany': '🇩🇪',
    'Greece': '🇬🇷',
    'Hungary': '🇭🇺',
    'Ireland': '🇮🇪',
    'Italy': '🇮🇹',
    'Latvia': '🇱🇻',
    'Lithuania': '🇱🇹',
    'Luxembourg': '🇱🇺',
    'Malta': '🇲🇹',
    'Netherlands': '🇳🇱',
    'Poland': '🇵🇱',
    'Portugal': '🇵🇹',
    'Romania': '🇷🇴',
    'Slovakia': '🇸🇰',
    'Slovenia': '🇸🇮',
    'Spain': '🇪🇸',
    'Sweden': '🇸🇪',
  };

  static const Map<String, String> _countryNamesSpanish = {
    'Austria': 'Austria',
    'Belgium': 'Bélgica',
    'Bulgaria': 'Bulgaria',
    'Croatia': 'Croacia',
    'Cyprus': 'Chipre',
    'Czechia': 'República Checa',
    'Denmark': 'Dinamarca',
    'Estonia': 'Estonia',
    'Finland': 'Finlandia',
    'France': 'Francia',
    'Germany': 'Alemania',
    'Greece': 'Grecia',
    'Hungary': 'Hungría',
    'Ireland': 'Irlanda',
    'Italy': 'Italia',
    'Latvia': 'Letonia',
    'Lithuania': 'Lituania',
    'Luxembourg': 'Luxemburgo',
    'Malta': 'Malta',
    'Netherlands': 'Países Bajos',
    'Poland': 'Polonia',
    'Portugal': 'Portugal',
    'Romania': 'Rumanía',
    'Slovakia': 'Eslovaquia',
    'Slovenia': 'Eslovenia',
    'Spain': 'España',
    'Sweden': 'Suecia',
  };
}
