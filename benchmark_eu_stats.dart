import 'dart:core';

void main() {
  final values = [
    ' "1.234,56" ',
    ' 1234,56 ',
    '"1234.56"',
    ' 1234 ',
    ' " 1.234.567,89 " ',
    '1,23',
    '1.23',
    '0,0',
  ];

  double parseOld(dynamic value) {
    double parsed = 0.0;
    if (value is num) {
      parsed = value.toDouble();
    } else if (value is String) {
      String cleaned = value.replaceAll('"', '').replaceAll(' ', '').trim();
      if (cleaned.contains('.') && cleaned.contains(',')) {
        cleaned = cleaned.replaceAll('.', '');
        cleaned = cleaned.replaceAll(',', '.');
      } else if (cleaned.contains(',')) {
        cleaned = cleaned.replaceAll(',', '.');
      }
      parsed = double.tryParse(cleaned) ?? 0.0;
    }
    return parsed;
  }

  final RegExp _cleanupRegex = RegExp(r'["\s]');

  double parseRegexClean(dynamic value) {
    if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      String cleaned = value.replaceAll(_cleanupRegex, '');
      if (cleaned.contains('.') && cleaned.contains(',')) {
        // Optimize here: replace '.' with '' and ',' with '.' at the same time is not possible with string.replaceAll chaining,
        // but chaining replaceAll on the same characters string is okay.
        cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else if (cleaned.contains(',')) {
        cleaned = cleaned.replaceAll(',', '.');
      }
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  // Verify correctness
  for (final val in values) {
    final oldRes = parseOld(val);
    final regexRes = parseRegexClean(val);
    if (oldRes != regexRes) {
      print('Mismatch on $val: old=$oldRes, regex=$regexRes');
      return;
    }
  }

  print('Warming up...');
  for (int i = 0; i < 100000; i++) {
    for (final val in values) {
      parseOld(val);
      parseRegexClean(val);
    }
  }

  print('Benchmarking...');
  final swOld = Stopwatch()..start();
  for (int i = 0; i < 1000000; i++) {
    for (final val in values) {
      parseOld(val);
    }
  }
  swOld.stop();

  final swRegex = Stopwatch()..start();
  for (int i = 0; i < 1000000; i++) {
    for (final val in values) {
      parseRegexClean(val);
    }
  }
  swRegex.stop();

  print('Old: ${swOld.elapsedMilliseconds}ms');
  print('Regex Clean: ${swRegex.elapsedMilliseconds}ms');
  print(
    'Improvement: ${((swOld.elapsedMilliseconds - swRegex.elapsedMilliseconds) / swOld.elapsedMilliseconds * 100).toStringAsFixed(2)}%',
  );
}
