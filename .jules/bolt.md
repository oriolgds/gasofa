## 2024-04-10 - O(1) Lookups in GasStationsProvider

**Learning:** When filtering lists using `.where()` that check containment within another list using `.contains()`, converting the target list to a `Set` first drastically reduces lookup complexity from O(N*M) to O(N). This is especially critical during app initialization where large cached station IDs lists (`cachedListIds`) are checked against the full `_stations` database.

**Action:** Look for instances of `.where((element) => list.contains(element))` and convert `list` to a `Set` prior to the `where` operation if the list is reasonably large or the operation is frequent.
