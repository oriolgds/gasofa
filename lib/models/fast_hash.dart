/// FNV-1a 32-bit hash algorithm to generate a unique integer ID for Isar collections from a String key.
/// Compatible with both native 64-bit VM and Web (dart2js 53-bit integer limit).
int fastHash(String string) {
  var hash = 0x811c9dc5;
  for (var i = 0; i < string.length; i++) {
    hash ^= string.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toSigned(32);
}
