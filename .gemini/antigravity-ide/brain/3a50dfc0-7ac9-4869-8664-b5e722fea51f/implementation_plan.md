# Implementation Plan - Fix Gas Station Search & Async Location Loading in List View

Fix an issue where the List View sometimes displays gas stations 20km+ away while missing cheaper stations in the user's immediate city/location (e.g. Alcañiz 902m away vs Caspe 21km away). This occurs due to race conditions during initial startup when fetching GPS position concurrently with regional gas station data, incomplete province loading when crossing regional/province boundaries, and caching limitations.

## User Review Required

> [!NOTE]
> All changes are internal to data-loading, state synchronization, and distance calculations in `GasStationsProvider`. The UI components and visual appearance remain unchanged, but list updates will be fast, accurate, and reliable.

## Proposed Changes

### Core Provider Logic

#### [MODIFY] [gas_stations_provider.dart](file:///home/oriolgds/Documentos/GitHub/gasofa/lib/providers/gas_stations_provider.dart)

1. **Fix `fetchUserLocation()` & GPS Resolution Flow**:
   - When fresh GPS coordinates (`_userPosition`) are acquired:
     - Automatically map coordinates to the user's primary province code and adjacent province codes.
     - Check if cached stations for these provinces exist in SQLite (`_databaseService.getStationsInBounds` / `getStationsByProvince`) and load them into `_stations` immediately for zero-latency UI updates.
     - Fetch any un-fetched province data from the network API for the user's current location and nearby provinces.
     - Recalculate distances for all stations against `_userPosition`.
     - Trigger `_updateListStationsAndSort()` and `_updateFilteredStationsAsync()` to refresh `_listStations` and `filteredStations`.

2. **Fix `performOptimizedInitialLoad()` Race Condition**:
   - Ensure `performOptimizedInitialLoad()` accurately handles the race condition when `fetchStations()` finishes before `fetchUserLocation()`.
   - If `_userPosition` arrives after initial network fetch, verify whether the user's GPS province and adjacent provinces were included in the initial fetch. If not, immediately execute a targeted fetch for the user's location without needing the user to switch screens.

3. **Fix `_fetchSpainStations()` & Province Fetching**:
   - Prioritize real GPS location (`_userPosition`) over stale restored preference names when resolving target provinces.
   - After awaiting `locationFuture`, verify that all province codes in `nearbyProvinceCodes` for the user's GPS location have actually been fetched from the network during the current session (using a `_sessionFetchedProvinces` set instead of relying solely on DB-restored `_loadedProvinceCodes`).

4. **Radius & Boundary Station Inclusion (`_updateFilteredStationsAsync`)**:
   - Ensure `sourceList` in `_updateFilteredStationsAsync()` includes all stations within `_searchRadiusKm` of `_userPosition` across all loaded provinces, preventing stations near province borders (e.g. Alcañiz in Teruel vs Caspe in Zaragoza) from being omitted.

---

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure existing provider tests and model logic compile and pass without regressions.

### Manual Verification
- Test app launch with GPS enabled: verify list screen immediately displays the closest gas stations in the user's current city/municipality (e.g., Alcañiz) within < 1km.
- Test changing search radius slider (e.g. 10km, 30km, 50km): verify cross-province stations update smoothly.
- Test context switching between List View and Map Screen: verify data consistency between screens.
