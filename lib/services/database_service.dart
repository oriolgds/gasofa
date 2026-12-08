import 'dart:io' show File;
import 'package:isar_plus/isar_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/station_entity.dart';
import '../models/brand_entity.dart';
import '../models/discount_plan.dart';
import '../models/eu_stat.dart';
import '../models/historical_price_record.dart';
import '../models/history_cache_entity.dart';
import '../models/user_discount.dart';
import '../models/community_price_entity.dart';
import '../models/french_name_entity.dart';
import '../models/fast_hash.dart';
import 'package:flutter/foundation.dart';
import 'db_helper.dart';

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
      final docsDir = await getApplicationDocumentsDirectory();
      dirPath = docsDir.path;
    }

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
      CommunityPriceEntitySchema,
    ];

    try {
      if (kIsWeb) {
        await Isar.initialize();
        return Isar.open(
          schemas: schemas,
          directory: dirPath,
          engine: IsarEngine.sqlite,
          inspector: kDebugMode,
        );
      } else {
        return await Isar.openAsync(
          schemas: schemas,
          directory: dirPath,
          inspector: kDebugMode,
        );
      }
    } catch (e) {
      debugPrint('Failed to open Isar database, deleting and recreating: $e');
      try {
        Isar.deleteDatabase(
          name: Isar.defaultName,
          directory: dirPath,
          engine: kIsWeb ? IsarEngine.sqlite : IsarEngine.isar,
        );
      } catch (deleteErr) {
        debugPrint('Failed to delete Isar database via Isar API: $deleteErr');
      }

      if (kIsWeb) {
        await deleteWebIndexedDB();
      } else {
        try {
          final files = [
            File('$dirPath/default.isar'),
            File('$dirPath/default.isar.lock'),
            File('$dirPath/default.sqlite'),
            File('$dirPath/default.sqlite-wal'),
            File('$dirPath/default.sqlite-shm'),
          ];
          for (final f in files) {
            if (f.existsSync()) {
              f.deleteSync();
            }
          }
        } catch (deleteErr) {
          debugPrint('Failed to delete old database files: $deleteErr');
        }
      }

      // Retry once after deletion
      if (kIsWeb) {
        return Isar.open(
          schemas: schemas,
          directory: dirPath,
          engine: IsarEngine.sqlite,
          inspector: kDebugMode,
        );
      } else {
        return await Isar.openAsync(
          schemas: schemas,
          directory: dirPath,
          inspector: kDebugMode,
        );
      }
    }
  }

  // ── French Names Cache ─────────────────────────────────────────────────────

  Future<DateTime?> getFrenchNamesLastUpdated() async {
    final isar = await db;
    final meta = isar.frenchNameMetadataEntitys.where().findFirst();
    return meta?.lastUpdated;
  }

  Future<Map<String, FrenchNameEntity>> getFrenchNames() async {
    final isar = await db;
    final list = isar.frenchNameEntitys.where().findAll();
    return {for (var e in list) e.stationId: e};
  }

  Future<void> saveFrenchNames(List<FrenchNameEntity> names) async {
    final isar = await db;
    isar.write((isar) {
      isar.frenchNameEntitys.clear();
      isar.frenchNameEntitys.putAll(names);

      isar.frenchNameMetadataEntitys.clear();
      isar.frenchNameMetadataEntitys.put(
        FrenchNameMetadataEntity()..lastUpdated = DateTime.now(),
      );
    });
  }

  // ── Brand cache ────────────────────────────────────────────────────────────

  /// Get all cached brands from the database
  Future<List<BrandEntity>> getAllBrands() async {
    final isar = await db;
    return isar.brandEntitys.where().findAll();
  }

  /// Replace all brands in the database with the fetched ones
  Future<void> saveBrands(List<BrandEntity> brands) async {
    final isar = await db;
    isar.write((isar) {
      isar.brandEntitys.clear();
      isar.brandEntitys.putAll(brands);
    });
  }

  /// Save a list of stations to the database
  Future<void> saveStations(List<StationEntity> stations) async {
    final isar = await db;
    isar.write((isar) {
      isar.stationEntitys.putAll(stations);
    });
  }

  /// Save multiple lists of stations for their respective provinces in a single transaction
  Future<void> saveStationsForProvinces(
    Map<String, List<StationEntity>> stationsByProvince,
  ) async {
    final isar = await db;
    isar.write((isar) {
      final provinceNames = stationsByProvince.keys.toList();
      final allStations = stationsByProvince.values.expand((e) => e).toList();

      // Delete old stations for all these provinces at once
      isar.stationEntitys
          .where()
          .anyOf(
            provinceNames,
            (q, String name) => q.provinceEqualTo(name, caseSensitive: false),
          )
          .deleteAll();

      // Insert all new stations at once
      isar.stationEntitys.putAll(allStations);
    });
  }

  /// Save a list of stations to the database for a specific province,
  /// replacing the old stations for that province to remove deleted stations.
  Future<void> saveStationsForProvince(
    List<StationEntity> stations,
    String provinceName,
  ) async {
    final isar = await db;
    isar.write((isar) {
      // Delete old stations for this province
      isar.stationEntitys
          .where()
          .provinceEqualTo(provinceName, caseSensitive: false)
          .deleteAll();
      // Insert new stations
      isar.stationEntitys.putAll(stations);
    });
  }

  /// Get all stations
  Future<List<StationEntity>> getAllStations() async {
    final isar = await db;
    return isar.stationEntitys.where().findAll();
  }

  /// Get stations by country code (ES, PT, FR, GB, IT)
  Future<List<StationEntity>> getStationsByCountry(String countryCode) async {
    final isar = await db;
    return isar.stationEntitys
        .where()
        .countryCodeEqualTo(countryCode)
        .findAll();
  }

  /// Replace all stations for a specific country
  Future<void> saveStationsForCountry(
    String countryCode,
    List<StationEntity> stations,
  ) async {
    final isar = await db;
    isar.write((isar) {
      // Delete old stations for this country
      isar.stationEntitys.where().countryCodeEqualTo(countryCode).deleteAll();
      // Insert new stations
      isar.stationEntitys.putAll(stations);
    });
  }

  /// Clear all stations for a specific country
  Future<void> clearStationsForCountry(String countryCode) async {
    final isar = await db;
    isar.write((isar) {
      isar.stationEntitys.where().countryCodeEqualTo(countryCode).deleteAll();
    });
  }

  /// Get stations by province
  Future<List<StationEntity>> getStationsByProvince(String provinceCode) async {
    final isar = await db;
    return isar.stationEntitys
        .where()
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
    return isar.stationEntitys
        .where()
        .latitudeBetween(minLat, maxLat)
        .and()
        .longitudeBetween(minLng, maxLng)
        .findAll();
  }

  /// Clear all data from all collections, except personalized user discounts (wallet).
  Future<void> clearAll() async {
    final isar = await db;
    isar.write((isar) {
      isar.stationEntitys.clear();
      isar.discountPlans.clear();
      isar.euStats.clear();
      isar.brandEntitys.clear();
      isar.historyCacheEntitys.clear();
      isar.historicalPriceRecords.clear();
      isar.frenchNameEntitys.clear();
      isar.frenchNameMetadataEntitys.clear();
    });
  }

  /// Save discount plans
  Future<void> saveDiscountPlans(List<DiscountPlan> plans) async {
    final isar = await db;
    isar.write((isar) {
      isar.discountPlans.clear();
      isar.discountPlans.putAll(plans);
    });
  }

  /// Save user discounts
  Future<void> saveUserDiscounts(List<UserDiscount> discounts) async {
    final isar = await db;
    isar.write((isar) {
      isar.userDiscounts.clear();
      isar.userDiscounts.putAll(discounts);
    });
  }

  /// Get all user discounts
  Future<List<UserDiscount>> getUserDiscounts() async {
    final isar = await db;
    return isar.userDiscounts.where().findAll();
  }

  /// Get all discount plans
  Future<List<DiscountPlan>> getDiscountPlans() async {
    final isar = await db;
    return isar.discountPlans.where().findAll();
  }

  /// Get count of stations
  Future<int> getCount() async {
    final isar = await db;
    return isar.stationEntitys.count();
  }

  /// Save EU Stats
  Future<void> saveEuStats(List<EuStat> stats) async {
    final isar = await db;
    isar.write((isar) {
      isar.euStats.clear(); // Ensure previous stats are removed
      isar.euStats.putAll(stats);
    });
  }

  /// Get EU Stats based on taxes flag
  Future<List<EuStat>> getEuStats(bool hasTaxes) async {
    final isar = await db;
    return isar.euStats.where().hasTaxesEqualTo(hasTaxes).findAll();
  }

  // ── History Cache ──────────────────────────────────────────────────────────

  /// Get TTL metadata for [stationId] + [interval], or null if absent.
  Future<HistoryCacheEntity?> getHistoryCacheMeta(
    String stationId,
    String interval,
  ) async {
    final isar = await db;
    final key = '${stationId}_$interval';
    return isar.historyCacheEntitys.where().cacheKeyEqualTo(key).findFirst();
  }

  /// Get cached price records for [stationId] + [interval], sorted by date.
  Future<List<HistoricalPriceRecord>> getHistoryRecords(
    String stationId,
    String interval,
  ) async {
    final isar = await db;
    return isar.historicalPriceRecords
        .where()
        .stationIdEqualTo(stationId)
        .and()
        .intervalEqualTo(interval)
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
    isar.write((isar) {
      // Delete old records for this station+interval
      isar.historicalPriceRecords
          .where()
          .stationIdEqualTo(stationId)
          .and()
          .intervalEqualTo(interval)
          .deleteAll();

      // Insert new records
      isar.historicalPriceRecords.putAll(records);

      // Upsert TTL metadata
      isar.historyCacheEntitys.put(
        HistoryCacheEntity()
          ..id = fastHash('${stationId}_$interval')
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
    isar.write((isar) {
      isar.historyCacheEntitys.clear();
      isar.historicalPriceRecords.clear();
    });
  }

  /// Clear all cached history entries + records for a station.
  Future<void> clearHistoryCache(String stationId) async {
    final isar = await db;
    isar.write((isar) {
      isar.historyCacheEntitys.where().stationIdEqualTo(stationId).deleteAll();
      isar.historicalPriceRecords
          .where()
          .stationIdEqualTo(stationId)
          .deleteAll();
    });
  }

  // ── Community Prices ──────────────────────────────────────────────────────

  /// Get cached community prices for [stationId] (filtering out expired >5 days).
  Future<List<CommunityPriceEntity>> getCommunityPrices(
    String stationId,
  ) async {
    final isar = await db;
    final list = isar.communityPriceEntitys
        .where()
        .stationIdEqualTo(stationId)
        .findAll();
    return list.where((e) => !e.isExpired).toList();
  }

  /// Save or update community price entities for a station.
  Future<void> saveCommunityPrices(List<CommunityPriceEntity> prices) async {
    final isar = await db;
    isar.write((isar) {
      isar.communityPriceEntitys.putAll(prices);
    });
  }

  /// Save a single community price entity.
  Future<void> saveCommunityPrice(CommunityPriceEntity price) async {
    final isar = await db;
    isar.write((isar) {
      isar.communityPriceEntitys.put(price);
    });
  }

  /// Returns a map of verified community price overrides: `stationId -> { fuelType -> price }`.
  /// Uses highest likes count as primary criteria, and most recent createdAt as tie-breaker.
  Future<Map<String, Map<String, double>>>
  getVerifiedCommunityPricesMap() async {
    final isar = await db;
    final allList = isar.communityPriceEntitys.where().findAll();
    final verifiedList = allList
        .where((e) => !e.isExpired && (e.isVerified || e.likes >= 3))
        .toList();

    // Sort by likes desc, then createdAt desc as tie-breaker
    verifiedList.sort((a, b) {
      final likesComp = b.likes.compareTo(a.likes);
      if (likesComp != 0) return likesComp;
      return b.createdAt.compareTo(a.createdAt);
    });

    final Map<String, Map<String, double>> resultMap = {};
    for (final entity in verifiedList) {
      resultMap.putIfAbsent(entity.stationId, () => {});
      if (!resultMap[entity.stationId]!.containsKey(entity.fuelType)) {
        resultMap[entity.stationId]![entity.fuelType] = entity.price;
      }
    }
    return resultMap;
  }
}
