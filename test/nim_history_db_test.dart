import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _ParsedRecord {
  final int rowId;
  final List<dynamic> values;
  _ParsedRecord(this.rowId, this.values);
}

class _RunRecord {
  final int runId;
  final String timestamp;
  final int fastestModelId;
  final int fastestTime;
  _RunRecord({
    required this.runId,
    required this.timestamp,
    required this.fastestModelId,
    required this.fastestTime,
  });
}

class _VarintResult {
  final int value;
  final int nextOffset;
  _VarintResult(this.value, this.nextOffset);
}

_VarintResult _readVarint(Uint8List data, int offset) {
  int res = 0;
  for (int i = 0; i < 9; i++) {
    if (offset + i >= data.length) {
      return _VarintResult(res, offset + i);
    }
    final int b = data[offset + i];
    if (i == 8) {
      res = (res << 8) | b;
      return _VarintResult(res, offset + 9);
    }
    res = (res << 7) | (b & 0x7F);
    if ((b & 0x80) == 0) {
      return _VarintResult(res, offset + i + 1);
    }
  }
  return _VarintResult(res, offset + 9);
}

_ParsedRecord? _parseRecord(Uint8List data, int offset) {
  int curr = offset;
  final payloadVar = _readVarint(data, curr);
  curr = payloadVar.nextOffset;

  final rowIdVar = _readVarint(data, curr);
  final int rowId = rowIdVar.value;
  curr = rowIdVar.nextOffset;

  final int recordStart = curr;

  final hdrSizeVar = _readVarint(data, curr);
  final int hdrSize = hdrSizeVar.value;
  curr = hdrSizeVar.nextOffset;

  final List<int> serialTypes = [];
  while (curr < recordStart + hdrSize && curr < data.length) {
    final stVar = _readVarint(data, curr);
    serialTypes.add(stVar.value);
    curr = stVar.nextOffset;
  }

  curr = recordStart + hdrSize;
  final List<dynamic> values = [];

  for (final st in serialTypes) {
    if (curr > data.length) break;
    if (st == 0) {
      values.add(null);
    } else if (st == 1) {
      values.add(data[curr] > 127 ? data[curr] - 256 : data[curr]);
      curr += 1;
    } else if (st == 2) {
      final bd = ByteData.sublistView(data, curr, curr + 2);
      values.add(bd.getInt16(0));
      curr += 2;
    } else if (st == 3) {
      int v = (data[curr] << 16) | (data[curr + 1] << 8) | data[curr + 2];
      if (v & 0x800000 != 0) v |= 0xFF000000;
      values.add(v);
      curr += 3;
    } else if (st == 4) {
      final bd = ByteData.sublistView(data, curr, curr + 4);
      values.add(bd.getInt32(0));
      curr += 4;
    } else if (st == 5) {
      int v = 0;
      for (int b = 0; b < 6; b++) {
        v = (v << 8) | data[curr + b];
      }
      if (v & 0x800000000000 != 0) v |= 0xFFFF000000000000;
      values.add(v);
      curr += 6;
    } else if (st == 6) {
      final bd = ByteData.sublistView(data, curr, curr + 8);
      values.add(bd.getInt64(0));
      curr += 8;
    } else if (st == 7) {
      final bd = ByteData.sublistView(data, curr, curr + 8);
      values.add(bd.getFloat64(0));
      curr += 8;
    } else if (st == 8) {
      values.add(0);
    } else if (st == 9) {
      values.add(1);
    } else if (st >= 12 && st % 2 == 0) {
      final int len = (st - 12) ~/ 2;
      curr += len;
      values.add(null);
    } else if (st >= 13 && st % 2 == 1) {
      final int len = (st - 13) ~/ 2;
      if (curr + len <= data.length) {
        final strBytes = data.sublist(curr, curr + len);
        values.add(utf8.decode(strBytes, allowMalformed: true));
      } else {
        values.add('');
      }
      curr += len;
    }
  }

  return _ParsedRecord(rowId, values);
}

List<String> parseFastestModelsFromSqlite(Uint8List bytes) {
  if (bytes.length < 100) return [];
  final bd = ByteData.sublistView(bytes);
  final int pageSize = bd.getUint16(16);
  if (pageSize == 0) return [];

  final Map<int, String> models = {};
  final List<_RunRecord> runs = [];

  final int pageCount = bytes.length ~/ pageSize;
  for (int p = 0; p < pageCount; p++) {
    final int pageStart = p * pageSize;
    final int pageHdr = p > 0 ? pageStart : pageStart + 100;
    if (pageHdr >= bytes.length) break;

    final int pType = bytes[pageHdr];
    if (pType == 13) {
      final int nCells = bd.getUint16(pageHdr + 3);
      final int ptrOffset = pageHdr + 8;

      for (int c = 0; c < nCells; c++) {
        if (ptrOffset + c * 2 + 2 > bytes.length) break;
        final int cellPtr = bd.getUint16(ptrOffset + c * 2);
        final int cellOffset = pageStart + cellPtr;
        if (cellOffset >= bytes.length) continue;

        try {
          final rec = _parseRecord(bytes, cellOffset);
          if (rec != null) {
            for (final v in rec.values) {
              if (v is String &&
                  v.contains('/') &&
                  !v.startsWith('SELECT') &&
                  !v.startsWith('CREATE') &&
                  !v.startsWith('HTTP') &&
                  !v.contains(' ')) {
                models[rec.rowId] = v;
              }
            }
            if (rec.values.length >= 5 &&
                rec.values[1] is String &&
                (rec.values[1] as String).contains('T') &&
                rec.values[3] is int &&
                rec.values[4] is int) {
              runs.add(_RunRecord(
                runId: rec.rowId,
                timestamp: rec.values[1] as String,
                fastestModelId: rec.values[3] as int,
                fastestTime: rec.values[4] as int,
              ));
            }
          }
        } catch (_) {}
      }
    }
  }

  runs.sort((a, b) => b.runId.compareTo(a.runId));

  final List<String> result = [];
  for (final run in runs) {
    final mName = models[run.fastestModelId];
    if (mName != null && !result.contains(mName)) {
      result.add(mName);
    }
  }
  return result;
}

void main() {
  test('Fetch and parse NIMStats history.db directly in pure Dart', () async {
    final response = await http.get(Uri.parse(
      'https://raw.githubusercontent.com/MauroDruwel/NIMStats/refs/heads/main/history.db',
    ));
    expect(response.statusCode, equals(200));

    final models = parseFastestModelsFromSqlite(response.bodyBytes);
    expect(models, isNotEmpty);
    print('Fastest models extracted from history.db: $models');
  });
}
