/// Brand matching metadata bundled with the app.
/// Logos are supplied by Geoportal station responses, not by this catalog.
library;

class BrandDefinition {
  final String id;
  final List<String> keywords;
  final List<String> countries;

  const BrandDefinition({
    required this.id,
    required this.keywords,
    required this.countries,
  });
}

const List<BrandDefinition> brandCatalog = [
  BrandDefinition(
    id: 'repsol',
    keywords: ['REPSOL', 'SOLRED'],
    countries: ['ES', 'PT', 'FR'],
  ),
  BrandDefinition(id: 'campsa', keywords: ['CAMPSA'], countries: ['ES']),
  BrandDefinition(
    id: 'cepsa',
    keywords: ['CEPSA', 'STAR24'],
    countries: ['ES', 'PT'],
  ),
  BrandDefinition(
    id: 'bp',
    keywords: ['BP', 'B.P.', 'BRITISH PETROLEUM'],
    countries: ['ES', 'PT', 'FR', 'IT', 'GB'],
  ),
  BrandDefinition(
    id: 'shell',
    keywords: ['SHELL', 'DISA'],
    countries: ['ES', 'PT', 'FR', 'IT', 'GB'],
  ),
  BrandDefinition(id: 'galp', keywords: ['GALP'], countries: ['ES', 'PT']),
  BrandDefinition(id: 'ballenoil', keywords: ['BALLENOIL'], countries: ['ES']),
  BrandDefinition(
    id: 'plenoil',
    keywords: ['PLENOIL', 'PLENERGY'],
    countries: ['ES', 'PT'],
  ),
  BrandDefinition(
    id: 'carrefour',
    keywords: ['CARREFOUR'],
    countries: ['ES', 'FR', 'IT'],
  ),
  BrandDefinition(
    id: 'alcampo',
    keywords: ['ALCAMPO', 'AUCHAN'],
    countries: ['ES', 'FR', 'IT', 'PT'],
  ),
  BrandDefinition(id: 'bonarea', keywords: ['BONAREA'], countries: ['ES']),
  BrandDefinition(id: 'moeve', keywords: ['MOEVE'], countries: ['ES', 'PT']),
  BrandDefinition(id: 'petronor', keywords: ['PETRONOR'], countries: ['ES']),
  BrandDefinition(
    id: 'q8',
    keywords: ['Q8', 'KUWAIT'],
    countries: ['ES', 'IT', 'GB', 'PT'],
  ),
  BrandDefinition(
    id: 'tamoil',
    keywords: ['TAMOIL'],
    countries: ['ES', 'IT', 'PT', 'GB'],
  ),
  BrandDefinition(id: 'meroil', keywords: ['MEROIL'], countries: ['ES']),
  BrandDefinition(id: 'nieves', keywords: ['NIEVES'], countries: ['ES']),
  BrandDefinition(
    id: 'autonetoil',
    keywords: ['AUTONETOIL'],
    countries: ['ES'],
  ),
  BrandDefinition(
    id: 'avia',
    keywords: ['AVIA'],
    countries: ['ES', 'FR', 'GB'],
  ),
  BrandDefinition(id: 'esclat', keywords: ['ESCLAT'], countries: ['ES']),
  BrandDefinition(id: 'petrocat', keywords: ['PETROCAT'], countries: ['ES']),
  BrandDefinition(
    id: 'petromiralles',
    keywords: ['PETROMIRALLES'],
    countries: ['ES'],
  ),
  BrandDefinition(
    id: 'pueyos cooperativa',
    keywords: ['COOPERATIVA PUEYOS'],
    countries: ['ES'],
  ),
  BrandDefinition(id: 'agla', keywords: ['AGLA'], countries: ['ES']),
  BrandDefinition(id: 'beroil', keywords: ['BEROIL'], countries: ['ES']),
  BrandDefinition(id: 'disa', keywords: ['DISA'], countries: ['ES', 'PT']),
  BrandDefinition(
    id: 'e-leclerc',
    keywords: ['E-LECLERC', 'LECLERC'],
    countries: ['ES', 'FR', 'PT'],
  ),
  BrandDefinition(id: 'eroski', keywords: ['EROSKI'], countries: ['ES']),
  BrandDefinition(
    id: 'gmoil',
    keywords: ['GMOIL', 'GM OIL', 'GM-OIL'],
    countries: ['ES'],
  ),
  BrandDefinition(id: 'ham', keywords: ['HAM'], countries: ['ES']),
  BrandDefinition(
    id: 'petroprix',
    keywords: ['PETROPRIX'],
    countries: ['ES', 'PT'],
  ),
  BrandDefinition(id: 'valcarce', keywords: ['VALCARCE'], countries: ['ES']),
  BrandDefinition(
    id: 'aneuoil',
    keywords: ['ANEUOIL', 'ANEU OIL', 'ANEU-OIL'],
    countries: ['ES'],
  ),
  BrandDefinition(id: 'benzoil', keywords: ['BENZOIL'], countries: ['ES']),
  BrandDefinition(id: 'condis', keywords: ['CONDIS'], countries: ['ES']),
  BrandDefinition(id: 'mapisaoil', keywords: ['MAPISAOIL'], countries: ['ES']),
  BrandDefinition(
    id: 'ortegal oil',
    keywords: ['ORTEGAL OIL', 'ORTEGAL'],
    countries: ['ES'],
  ),
  BrandDefinition(
    id: 'pandora-energy',
    keywords: ['PANDORA ENERGY', 'PANDORA-ENERGY', 'PANDORA'],
    countries: ['ES'],
  ),
  BrandDefinition(id: 'petrem', keywords: ['PETREM'], countries: ['ES']),
  BrandDefinition(
    id: 'supeco',
    keywords: ['SUPECO'],
    countries: ['ES', 'FR', 'IT'],
  ),
  BrandDefinition(id: 'fercam', keywords: ['FERCAM'], countries: ['ES']),
  BrandDefinition(
    id: 'intermarche',
    keywords: ['INTERMARCHE', 'INTERMARCHÉ'],
    countries: ['FR', 'PT'],
  ),
  BrandDefinition(
    id: 'oz energia',
    keywords: ['OZ ENERGIA', 'OZ-ENERGIA'],
    countries: ['PT'],
  ),
  BrandDefinition(id: 'prio', keywords: ['PRIO'], countries: ['PT']),
  BrandDefinition(
    id: 'tfuel',
    keywords: ['TFUEL', 'T FUEL', 'T-FUEL'],
    countries: ['ES'],
  ),
  BrandDefinition(
    id: 'rede energia',
    keywords: ['REDE ENERGIA', 'REDE-ENERGIA'],
    countries: ['PT'],
  ),
  BrandDefinition(id: 'elan', keywords: ['ELAN'], countries: ['FR']),
  BrandDefinition(id: 'elf', keywords: ['ELF'], countries: ['FR']),
  BrandDefinition(
    id: 'esso',
    keywords: ['ESSO'],
    countries: ['FR', 'IT', 'GB'],
  ),
  BrandDefinition(
    id: 'total',
    keywords: ['TOTAL', 'TOTALENERGIES', 'TOTAL ENERGIES'],
    countries: ['ES', 'FR', 'IT', 'GB'],
  ),
  BrandDefinition(
    id: 'petrovalles',
    keywords: ['PETRO VALLES', 'PETROVALLES', 'PETRO-VALLES'],
    countries: ['ES'],
  ),
];
