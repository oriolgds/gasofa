library;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class MapLayerConfig {
  static String _cartoUrl(String style) {
    final apiKey = dotenv.env['CARTO'] ?? '';
    final keyParam = apiKey.isNotEmpty ? '?key=$apiKey' : '';
    return 'https://a.basemaps.cartocdn.com/$style/{z}/{x}/{y}{r}.png$keyParam';
  }

  static List<Map<String, String>> get layers => [
    {
      'nameKey': 'google_maps',
      'url': 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}&scale=2',
      'retinaMode': 'false',
    },
    {
      'nameKey': 'esri_street',
      'url':
          'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}',
    },
    {
      'nameKey': 'standard_osm',
      'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    },
    {'nameKey': 'carto_light', 'url': _cartoUrl('light_all')},
    {'nameKey': 'carto_dark', 'url': _cartoUrl('dark_all')},
    {
      'nameKey': 'topographic',
      'url': 'https://a.tile.opentopomap.org/{z}/{x}/{y}.png',
    },
    {
      'nameKey': 'satellite',
      'url':
          'https://www.ign.es/wmts/pnoa-ma?request=GetTile&layer=OI.OrthoimageCoverage&TileMatrixSet=GoogleMapsCompatible&TileMatrix={z}&TileCol={x}&TileRow={y}&format=image/jpeg&Service=WMTS&Version=1.0.0',
      'overlayUrl': _cartoUrl('rastertiles/voyager_only_labels'),
    },
  ];

  static bool isValidIndex(int index) =>
      index >= 0 && index < MapLayerConfig.layers.length;

  static Map<String, String> layerAt(int index) {
    final layers = MapLayerConfig.layers;
    if (index < 0 || index >= layers.length) {
      return layers.first;
    }
    return layers[index];
  }
}
