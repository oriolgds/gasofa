import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/station_entity.dart';
import '../models/brand_entity.dart';
import '../models/discount_plan.dart';
import '../models/eu_stat.dart';
import '../models/historical_price_record.dart';
import '../models/history_cache_entity.dart';
import '../models/user_discount.dart';
import '../models/french_name_entity.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  Future<Isar>? _dbFuture;

  Future<Isar> get db {
    _dbFuture ??= _initDB().catchError((e) {
      _dbFuture = null; // Reset on failure so the next call tries again
      throw e;
    });
    return _dbFuture!;
  }

  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  DatabaseService._internal() {
    // Eagerly start DB initialization
    db.ignore();
  }

  Future<Isar> _initDB() async {
    String dirPath = '';
    if (!kIsWeb) {
      final supportDir = await getApplicationSupportDirectory();
      dirPath = supportDir.path;
    }

    if (Isar.instanceNames.isEmpty) {
      int maxRetries = 20; // Increased retries
      final schemas = [
        StationEntitySchema,
        DiscountPlanSchema,
        EuStatSchema,
        BrandEntitySchema,
        UserDiscountSchema,
        HistoryCacheEntitySchema,
        HistoricalPriceRecordSchema,
        FrenchNameEntitySchema,
        FrenchNameMetadataEntitySchema,
      ];

      for (int i = 0; i < maxRetries; i++) {
        // Yield to the event loop before attempting to open the DB to prevent UI hangs during tight retry loops
        await Future.delayed(Duration.zero);
        try {
          return await Isar.open(
            schemas,
            directory: dirPath,
            inspector: kDebugMode,
          );
        } catch (e) {
          final errorStr = e.toString();
          if (errorStr.contains('MdbxError (11)') ||
              errorStr.contains('Try again') ||
              errorStr.contains('EAGAIN')) {
            if (i == maxRetries - 1) rethrow;
            await Future.delayed(
              Duration(milliseconds: 100 + (i * 50)),
            ); // Longer backoff
          } else {
            rethrow;
          }
        }
      }
    }
    return Future.value(Isar.getInstance());
  }

  // ── French Names Cache ─────────────────────────────────────────────────────

  Future<DateTime?> getFrenchNamesLastUpdated() async {
    final isar = await db;
    final meta = await isar.frenchNameMetadataEntitys.where().findFirst();
    return meta?.lastUpdated;
  }

  Future<Map<String, FrenchNameEntity>> getFrenchNames() async {
    final isar = await db;
    final list = await isar.frenchNameEntitys.where().findAll();
    return {for (var e in list) e.stationId: e};
  }

  Future<void> saveFrenchNames(List<FrenchNameEntity> names) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.frenchNameEntitys.clear();
      await isar.frenchNameEntitys.putAll(names);

      await isar.frenchNameMetadataEntitys.clear();
      await isar.frenchNameMetadataEntitys.put(
        FrenchNameMetadataEntity()..lastUpdated = DateTime.now(),
      );
    });
  }

  // ── Brand cache ────────────────────────────────────────────────────────────

  /// Get all cached brands from the database
  Future<List<BrandEntity>> getAllBrands() async {
    final isar = await db;
    return await isar.brandEntitys.where().findAll();
  }

  /// Replace all brands in the database with the fetched ones
  Future<void> saveBrands(List<BrandEntity> brands) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.brandEntitys.clear();
      await isar.brandEntitys.putAll(brands);
    });
  }

  /// Save a list of stations to the database
  Future<void> saveStations(List<StationEntity> stations) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.stationEntitys.putAll(stations);
    });
  }

  /// Save multiple lists of stations for their respective provinces in a single transaction
  Future<void> saveStationsForProvinces(
    Map<String, List<StationEntity>> stationsByProvince,
  ) async {
    final isar = await db;
    await isar.writeTxn(() async {
      final provinceNames = stationsByProvince.keys.toList();
      final allStations = stationsByProvince.values.expand((e) => e).toList();

      // Delete old stations for all these provinces at once
      await isar.stationEntitys
          .filter()
          .anyOf(
            provinceNames,
            (q, String name) => q.provinceEqualTo(name, caseSensitive: false),
          )
          .deleteAll();

      // Insert all new stations at once
      await isar.stationEntitys.putAll(allStations);
    });
  }

  /// Save a list of stations to the database for a specific province,
  /// replacing the old stations for that province to remove deleted stations.
  Future<void> saveStationsForProvince(
    List<StationEntity> stations,
    String provinceName,
  ) async {
    final isar = await db;
    await isar.writeTxn(() async {
      // Delete old stations for this province
      await isar.stationEntitys
          .filter()
          .provinceEqualTo(provinceName, caseSensitive: false)
          .deleteAll();
      // Insert new stations
      await isar.stationEntitys.putAll(stations);
    });
  }

  /// Get all stations
  Future<List<StationEntity>> getAllStations() async {
    final isar = await db;
    return await isar.stationEntitys.where().findAll();
  }

  /// Get stations by country code (ES, PT, FR, GB, IT)
  Future<List<StationEntity>> getStationsByCountry(String countryCode) async {
    final isar = await db;
    return await isar.stationEntitys
        .filter()
        .countryCodeEqualTo(countryCode)
        .findAll();
  }

  /// Replace all stations for a specific country
  Future<void> saveStationsForCountry(
    String countryCode,
    List<StationEntity> stations,
  ) async {
    final isar = await db;
    await isar.writeTxn(() async {
      // Delete old stations for this country
      await isar.stationEntitys
          .filter()
          .countryCodeEqualTo(countryCode)
          .deleteAll();
      // Insert new stations
      await isar.stationEntitys.putAll(stations);
    });
  }

  /// Clear all stations for a specific country
  Future<void> clearStationsForCountry(String countryCode) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.stationEntitys
          .filter()
          .countryCodeEqualTo(countryCode)
          .deleteAll();
    });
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

  /// Get stations within a bounding box
  Future<List<StationEntity>> getStationsInBounds(
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  ) async {
    final isar = await db;
    // Uses the composite index on latitude and longitude
    return await isar.stationEntitys
        .where()
        .latitudeBetween(minLat, maxLat)
        .filter()
        .longitudeBetween(minLng, maxLng)
        .findAll();
  }

  /// Clear all data from all collections, except personalized user discounts (wallet).
  Future<void> clearAll() async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.stationEntitys.clear();
      await isar.discountPlans.clear();
      await isar.euStats.clear();
      await isar.brandEntitys.clear();
      await isar.historyCacheEntitys.clear();
      await isar.historicalPriceRecords.clear();
      await isar.frenchNameEntitys.clear();
      await isar.frenchNameMetadataEntitys.clear();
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

  /// Save user discounts
  Future<void> saveUserDiscounts(List<UserDiscount> discounts) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.userDiscounts.clear();
      await isar.userDiscounts.putAll(discounts);
    });
  }

  /// Get all user discounts
  Future<List<UserDiscount>> getUserDiscounts() async {
    final isar = await db;
    return await isar.userDiscounts.where().findAll();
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
    return await isar.euStats
        .where()
        .filter()
        .hasTaxesEqualTo(hasTaxes)
        .findAll();
  }

  // ── History Cache ──────────────────────────────────────────────────────────

  /// Get TTL metadata for [stationId] + [interval], or null if absent.
  Future<HistoryCacheEntity?> getHistoryCacheMeta(
    String stationId,
    String interval,
  ) async {
    final isar = await db;
    final key = '${stationId}_$interval';
    return isar.historyCacheEntitys
        .where()
        .cacheKeyEqualTo(key)
        .findFirstSync();
  }

  /// Get cached price records for [stationId] + [interval], sorted by date.
  Future<List<HistoricalPriceRecord>> getHistoryRecords(
    String stationId,
    String interval,
  ) async {
    final isar = await db;
    return isar.historicalPriceRecords
        .where()
        .stationIdIntervalEqualTo(stationId, interval)
        .sortByDate()
        .findAll();
  }

  /// Save (upsert) a batch of price records + TTL metadata in one transaction.
  Future<void> saveHistoryRecords(
    String stationId,
    String interval,
    List<HistoricalPriceRecord> records,
  ) async {
    final isar = await db;
    await isar.writeTxn(() async {
      // Delete old records for this station+interval
      await isar.historicalPriceRecords
          .where()
          .stationIdIntervalEqualTo(stationId, interval)
          .deleteAll();

      // Insert new records
      await isar.historicalPriceRecords.putAll(records);

      // Upsert TTL metadata
      await isar.historyCacheEntitys.put(
        HistoryCacheEntity()
          ..cacheKey = '${stationId}_$interval'
          ..stationId = stationId
          ..interval = interval
          ..cachedAt = DateTime.now(),
      );
    });
  }

  /// Clear all cached history entries + records for all stations.
  Future<void> clearAllHistoryCache() async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.historyCacheEntitys.clear();
      await isar.historicalPriceRecords.clear();
    });
  }

  /// Clear all cached history entries + records for a station.
  Future<void> clearHistoryCache(String stationId) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.historyCacheEntitys
          .filter()
          .stationIdEqualTo(stationId)
          .deleteAll();
      await isar.historicalPriceRecords
          .filter()
          .stationIdEqualTo(stationId)
          .deleteAll();
    });
  }
}
