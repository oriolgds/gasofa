import 'dart:io';

void main() async {
  final file = File('lib/providers/gas_stations_provider.dart');
  var content = await file.readAsString();

  final oldCode = '''
  /// Helper to fetch and save a batch of provinces.
  Future<void> _fetchAndSaveProvincesBatch(List<String> codes, List<Province> allProvinces) async {
    for (final provinceCode in codes) {
      // Don't refetch if already successfully loaded this session
      if (_loadedProvinceCodes.contains(provinceCode)) continue;

      final provinceName = allProvinces
          .firstWhere((p) => p.id == provinceCode, orElse: () => Province(id: provinceCode, name: provinceCode))
          .name;

      try {
        final stations = await _apiService.fetchStationsByProvince(provinceCode);
        final entities = stations.map((s) => StationEntity.fromGasStation(s)).toList();

        await _databaseService.saveStationsForProvince(entities, provinceName);
        _loadedProvinceCodes.add(provinceCode);

        // Update in-memory list
        final allEntities = await _databaseService.getAllStations();
        _stations = allEntities.map((e) => e.toGasStation()).toList();

        if (_userPosition != null) {
          _distanceService.calculateDistances(_stations, _userPosition!.latitude, _userPosition!.longitude);
        }

        notifyListeners(); // Keep UI updated incrementally
      } catch (e, stack) {
        _logError('Error loading province \$provinceName', e, stack);
        // We gracefully swallow errors here so one bad province doesn't halt the whole process.
        // It will just fall back to whatever is cached in the Isar DB for this province.
      }
    }
  }
''';

  final newCode = '''
  /// Helper to fetch and save a batch of provinces.
  Future<void> _fetchAndSaveProvincesBatch(List<String> codes, List<Province> allProvinces) async {
    // 1. Filter out already loaded provinces
    final codesToFetch = codes.where((code) => !_loadedProvinceCodes.contains(code)).toList();
    if (codesToFetch.isEmpty) return;

    // 2. Fetch all required provinces concurrently
    final fetchFutures = codesToFetch.map((provinceCode) async {
      final provinceName = allProvinces
          .firstWhere((p) => p.id == provinceCode, orElse: () => Province(id: provinceCode, name: provinceCode))
          .name;

      try {
        final stations = await _apiService.fetchStationsByProvince(provinceCode);
        final entities = stations.map((s) => StationEntity.fromGasStation(s)).toList();
        return {
          'code': provinceCode,
          'name': provinceName,
          'entities': entities,
          'error': null,
        };
      } catch (e, stack) {
        _logError('Error loading province \$provinceName', e, stack);
        return {
          'code': provinceCode,
          'name': provinceName,
          'entities': <StationEntity>[],
          'error': e,
        };
      }
    });

    final results = await Future.wait(fetchFutures);

    // 3. Save successful fetches to the database sequentially
    bool hasUpdates = false;
    for (final result in results) {
      if (result['error'] != null) continue; // Swallow errors gracefully as before

      final entities = result['entities'] as List<StationEntity>;
      final provinceName = result['name'] as String;
      final provinceCode = result['code'] as String;

      await _databaseService.saveStationsForProvince(entities, provinceName);
      _loadedProvinceCodes.add(provinceCode);
      hasUpdates = true;
    }

    // 4. Update in-memory list and recalculate distances exactly once (if any updates occurred)
    if (hasUpdates) {
      final allEntities = await _databaseService.getAllStations();
      _stations = allEntities.map((e) => e.toGasStation()).toList();

      if (_userPosition != null) {
        _distanceService.calculateDistances(_stations, _userPosition!.latitude, _userPosition!.longitude);
      }

      notifyListeners(); // Keep UI updated incrementally
    }
  }
''';

  if (content.contains(oldCode.trim())) {
    content = content.replaceFirst(oldCode.trim(), newCode.trim());
    await file.writeAsString(content);
    print('Patched successfully!');
  } else {
    print('Failed to find exact old code.');
  }
}
