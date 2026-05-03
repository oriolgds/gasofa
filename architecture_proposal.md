# Architecture Proposal: High-Performance Gas Station App

## Overview
This document outlines a highly optimized architecture for handling large datasets of gas stations (especially the heavy regional load in Spain), ensuring zero jank, seamless map exploration, and lightning-fast context switching. We leverage Isar's maximum capabilities combined with Dart Isolates and reactive state management.

---

## 1. Isar Schema & Indexing Recommendations

To maximize Isar's performance for map rendering and sorting, we must shift from in-memory array filtering to database-level querying.

### Spatial Indexing via Geohashing
Isar does not natively support 2D spatial indexes (like R-Trees in PostGIS), but querying multiple `between` conditions on `latitude` and `longitude` can be slow on large datasets.
- **Recommendation:** Implement **Geohashing**. Add a `geohash` property to `StationEntity` (e.g., length 5 or 6).
- **Index:** Create an index on `geohash` to allow fast prefix matching for bounding boxes.

### Composite Indexes
If users frequently filter by fuel type and sort by price, create composite indexes to avoid in-memory sorting.
```dart
@collection
class StationEntity {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String ideess;

  // Geohash for spatial queries
  @Index(type: IndexType.value)
  late String geohash;

  @Index()
  late String province;

  @Index()
  late String countryCode;

  // Composite indexes for fast price sorting within a region
  @Index(composite: [CompositeIndex('priceGasolina95')])
  late String province_price95;

  double? priceGasolina95;
  // ... other fuel prices
}
```

---

## 2. Background Processing (Initial Load & Sync)

Currently, parsing large JSON arrays and mapping them blocks the main thread, and even `Future.delayed(Duration.zero)` chunking introduces micro-stutters.

### Isolate-Driven Database Writes
Since Isar supports multi-isolate access, move the *entire network-to-database pipeline* into a background isolate.
1. **Spawn Isolate:** Use `Isolate.run()` to start a background task.
2. **Fetch & Parse:** Perform the HTTP request and parse the JSON entirely in the background.
3. **Write to Isar:** Open the Isar instance inside the isolate and perform the `putAll` transaction.
4. **Result:** The main thread experiences *zero* serialization or DB write overhead.

### Initial UI Load
- Do not load all stations into a single `List<GasStation>` memory buffer.
- Query only the stations needed for the initial viewport or list view using Isar's `limit()` and `offset()`.
- Use a background isolate to map `StationEntity` to `GasStation` domain objects before passing them back to the main thread.

---

## 3. Map Exploration

When the user pans the map, we want to fetch bounding-box data efficiently and avoid redundant network calls.

### Reactive Map with Isar Watchers
1. **Query:** Use Isar's `.filter().geohashStartsWith(prefix)` or `latitudeBetween().and().longitudeBetween()` for the current viewport.
2. **Watchers:** Use `query.watch(fireImmediately: true)`. The map UI subscribes to this stream.
3. **State Updates:** If background network isolates update the DB, Isar automatically pushes the new data through the watcher stream to the map, triggering a reactive UI update without manual orchestration.

### Preventing Redundant Network Calls (Sync Meta-Table)
Create a new Isar collection `RegionSyncEntity` to track when a region (Province or Geohash prefix) was last updated.
```dart
@collection
class RegionSyncEntity {
  Id id = Isar.autoIncrement;
  @Index(unique: true, replace: true)
  late String regionId; // e.g., 'es_madrid' or geohash 'ezj'
  late DateTime lastSyncedAt;
}
```
When panning to a new bounding box:
1. Determine the required regions.
2. Query `RegionSyncEntity`. If `lastSyncedAt` is less than 30 minutes ago, **skip the network call**.
3. If stale, dispatch a background isolate to fetch and update the DB. The Isar watcher handles updating the map implicitly.

---

## 4. Search & Return (Context Switching)

When users search for a new city, sort data, and return, the transition must be instant.

### The Problem
Sorting by combined distance and price dynamically (`_sortListStationsAsync`) is expensive. Recomputing it on every context switch causes delays.

### The Solution: Multi-Layered Cache & Memoization
1. **LRU Context Cache:**
   Implement an LRU (Least Recently Used) cache within the provider (e.g., using `quiver`'s `LruMap`).
   - **Key:** A hash of `(Latitude, Longitude, Radius, FuelType, SortMode)`.
   - **Value:** The sorted `List<GasStation>`.
   When returning to a previous location/search, check the LRU cache. If the data is present, emit it synchronously.

2. **Distance Pre-computation via Isolate:**
   If a cache miss occurs, farm out the Haversine distance calculation and sorting to an Isolate using `compute()`. Pass only the necessary localized subset of stations from Isar to the Isolate, rather than the entire country's database.

3. **Separate Map and List Providers:**
   Split `GasStationsProvider` into `MapProvider` (reactive, driven by Isar Watchers, spatial queries) and `ListProvider` (driven by the context LRU cache and isolate sorting). This prevents list-sorting operations from starving map-rendering operations.

---

## 5. Recommended State Management Flow

1. **Boot:** Open Isar. `MapProvider` establishes a watcher on the user's current GPS bounding box. `ListProvider` checks the LRU cache or dispatches a sort isolate.
2. **Pan Map:**
   - Debounce the map center change.
   - Update the Isar watcher query bounds.
   - Check `RegionSyncEntity`. If a network fetch is needed, spawn an isolate.
3. **Background Sync:** Isolate fetches data, writes to Isar, updates `RegionSyncEntity`. Isar watcher automatically emits new data to `MapProvider`. Map repaints.
4. **Search/Switch Context:** User searches a city. `ListProvider` generates a state key. If cached, render instantly. If not, query Isar for the city's bounding box, run the sort isolate, store in LRU cache, and render.