import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/station_entity.dart';
import '../models/brand_cache_entity.dart';
import '../models/discount_plan.dart';
import '../models/eu_stat.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  late Future<Isar> db;

  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  DatabaseService._internal() {
    db = _initDB();
  }

  Future<Isar> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [StationEntitySchema, DiscountPlanSchema, EuStatSchema, BrandCacheEntitySchema],
        directory: dir.path,
        inspector: kDebugMode,
      );
    }
    return Future.value(Isar.getInstance());
  }

  // ── Brand cache ────────────────────────────────────────────────────────────

  /// Return the cached raw JSON for the brand manifest, or null if not yet stored.
  Future<String?> getBrandCacheJson() async {
    final isar = await db;
    final entry = await isar.brandCacheEntitys.get(1);
    return entry?.rawJson;
  }

  /// Persist the raw JSON returned by the brand manifest API.
  Future<void> saveBrandCacheJson(String rawJson) async {
    final isar = await db;
    final entry = BrandCacheEntity()
      ..id = 1
      ..rawJson = rawJson
      ..cachedAtMs = DateTime.now().millisecondsSinceEpoch;
    await isar.writeTxn(() => isar.brandCacheEntitys.put(entry));
  }

  /// Save a list of stations to the database
  Future<void> saveStations(List<StationEntity> stations) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.stationEntitys.putAll(stations);
    });
  }

  /// Get all stations
  Future<List<StationEntity>> getAllStations() async {
    final isar = await db;
    return await isar.stationEntitys.where().findAll();
  }

  /// Get stations by province
  Future<List<StationEntity>> getStationsByProvince(String provinceCode) async {
    // Note: The API returns province names or IDs. We store what the API gives us.
    // If filtering by ID is needed, ensure the model has it.
    // For now assuming we filter by filtering the full list or using a query if we had strict IDs.
    // Since 'province' field in entity is the name, we might need adjustments if we filter by code '08'.
    // However, the provider often deals with codes. Let's see what the API returns in 'Provincia'.
    // It returns names usually like "BARCELONA".

    final isar = await db;
    // Simple implementation: return all and let provider filter or implement exact match if we know the string
    // But optimal is database filtering.
    // Let's assume for now we want everything and filter in memory or get all.
    return await isar.stationEntitys
        .filter()
        .provinceContains(provinceCode, caseSensitive: false)
        .findAll();
  }

  /// Clear all data
  Future<void> clearAll() async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.stationEntitys.clear();
      await isar.discountPlans.clear();
    });
  }

  /// Save discount plans
  Future<void> saveDiscountPlans(List<DiscountPlan> plans) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.discountPlans.clear();
      await isar.discountPlans.putAll(plans);
    });
  }

  /// Get all discount plans
  Future<List<DiscountPlan>> getDiscountPlans() async {
    final isar = await db;
    return await isar.discountPlans.where().findAll();
  }

  /// Get count of stations
  Future<int> getCount() async {
    final isar = await db;
    return await isar.stationEntitys.count();
  }

  /// Save EU Stats
  Future<void> saveEuStats(List<EuStat> stats) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.euStats.clear(); // Ensure previous stats are removed
      await isar.euStats.putAll(stats);
    });
  }

  /// Get EU Stats based on taxes flag
  Future<List<EuStat>> getEuStats(bool hasTaxes) async {
    final isar = await db;
    return await isar.euStats.where().filter().hasTaxesEqualTo(hasTaxes).findAll();
  }
}
