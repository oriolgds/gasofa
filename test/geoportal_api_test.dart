import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasofa/models/fuel_type.dart';
import 'package:gasofa/models/station_entity.dart';
import 'package:gasofa/services/api_service.dart';

Map<String, dynamic> _response(
  int productId,
  double price, {
  String? image = 'symbols\\logosEESS\\4554.png',
}) {
  return {
    'productId': productId,
    'body': jsonEncode({
      'estaciones': [
        {
          'precio': price,
          'estacion': {
            'id': 1639,
            'rotulo': 'GALP',
            'direccion': 'AVENIDA DE GAVÁ',
            'codPostal': '08840',
            'provincia': 'BARCELONA',
            'municipio': 'VILADECANS',
            'localidad': 'VILADECANS',
            'coordenadaX_dec': 2.015861,
            'coordenadaY_dec': 41.312194,
            'horario': 'L-D: 24H',
            'imagenEESS': image,
          },
        },
      ],
    }),
  };
}

void main() {
  test('merges Geoportal product prices and station fields', () {
    final stations = ApiService.parseGeoportalResponses([
      _response(1, 1.449),
      _response(4, 1.549),
    ]);

    expect(stations, hasLength(1));
    final station = stations.single;
    expect(station.id, '1639');
    expect(station.name, 'GALP');
    expect(station.province, 'Barcelona');
    expect(station.getPrice(FuelType.gasolina95), 1.449);
    expect(station.getPrice(FuelType.dieselA), 1.549);
    expect(station.getPrice(FuelType.gasolina98), isNull);
    expect(station.brand, 'Galp');
    expect(
      station.logoUrl,
      'https://geoportal.minetur.gob.es/symbols/logosEESS/4554.png',
    );
  });

  test('keeps a station logo when another product omits it', () {
    final stations = ApiService.parseGeoportalResponses([
      _response(1, 1.449),
      _response(4, 1.549, image: null),
    ]);

    expect(stations.single.logoUrl, isNotNull);
  });

  test('uses canonical province names from Geoportal provinces', () {
    final province = Province.fromJson({'id': '01', 'nombre': 'ARABA/ÁLAVA'});

    expect(province.id, '01');
    expect(province.name, 'Álava');
  });

  test('preserves the Geoportal logo in the station cache model', () {
    final stations = ApiService.parseGeoportalResponses([_response(1, 1.449)]);
    final restored = StationEntity.fromGasStation(
      stations.single,
    ).toGasStation();

    expect(restored.logoUrl, stations.single.logoUrl);
  });
}
