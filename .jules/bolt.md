## 2024-05-01 - Parallel Array Sorting Optimization
**Learning:** Flutter compute isolates perform significantly better when garbage collection overhead is minimized during large list sorts (e.g., thousands of gas stations). Allocating wrapper classes like `_SortItem` for each item inside the isolate creates excessive memory pressure and increases synchronous execution time.
**Action:** When sorting large lists based on computed properties, use pre-computed unboxed arrays (`Float64List` from `dart:typed_data`) and sort a parallel array of indices (`List<int>.generate`). Always include inline comments explaining the performance strategy.

## 2024-05-02 - CSV Parsing Memory Optimization
**Learning:** Using `String.split('\n')` on large multi-line strings (like CSVs or big API responses) allocates a massive intermediate list of strings, causing severe memory spikes and potential Out Of Memory (OOM) crashes in Dart/Flutter.
**Action:** When parsing large string data, always avoid `.split()`. Process the string sequentially using a `while` loop with `indexOf('\n', start)` and `.substring(start, end)` to keep peak memory allocation low and reduce garbage collection pauses.
