/// FNV-1a 64-bit hash algorithm to generate a unique 64-bit integer ID for Isar collections from a String key.
int fastHash(String string) {
  var hash = 0xcbf29ce484222325;
  var i = 0;
  while (i < string.length) {
    final codeUnit = string.codeUnitAt(i++);
    hash ^= codeUnit;
    hash *= 0x100000001b3;
  }
  return hash.toSigned(64);
}
