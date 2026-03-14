import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import '../models/eu_stat.dart';

class EuStatsProvider with ChangeNotifier {
  static const String _withTaxesUrl = 'https://energy.ec.europa.eu/document/download/264c2d0f-f161-4ea3-a777-78faae59bea0_en?filename=Weekly%20Oil%20Bulletin%20Weekly%20prices%20with%20Taxes%20-%202024-02-19.xlsx';
  static const String _withoutTaxesUrl = 'https://energy.ec.europa.eu/document/download/78311f92-68f8-4b82-b5cf-1293beeaae77_en?filename=Weekly%20Oil%20Bulletin%20Weekly%20prices%20without%20taxes%20-%202024-02-19.xlsx';

  List<EuStat> _statsWithTaxes = [];
  List<EuStat> _statsWithoutTaxes = [];
  bool _isLoading = false;
  String? _error;

  List<EuStat> get statsWithTaxes => _statsWithTaxes;
  List<EuStat> get statsWithoutTaxes => _statsWithoutTaxes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  EuStatsProvider() {
    fetchData();
  }

  Future<void> fetchData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _statsWithTaxes = await _fetchAndParse(_withTaxesUrl);
      _statsWithoutTaxes = await _fetchAndParse(_withoutTaxesUrl);
    } catch (e) {
      _error = 'Error al cargar las estadísticas de la UE: $e';
      print(_error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<EuStat>> _fetchAndParse(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Failed to load data from $url');
    }

    final bytes = response.bodyBytes;
    final decoder = SpreadsheetDecoder.decodeBytes(bytes);
    final stats = <EuStat>[];

    // Read the first table
    if (decoder.tables.keys.isEmpty) return stats;
    final sheet = decoder.tables.keys.first;
    final table = decoder.tables[sheet]!;

    // Find the starting row where countries begin
    int? startRow;
    for (int i = 0; i < table.maxRows; i++) {
      final row = table.rows[i];
      if (row.isNotEmpty && row[0] != null) {
        final val = row[0].toString().trim();
        // The list usually starts with Austria or Belgium. Let's look for "Austria"
        if (val.toLowerCase() == 'austria') {
          startRow = i;
          break;
        }
      }
    }

    if (startRow == null) {
      throw Exception('Could not find the start of the country data');
    }

    // Process rows until we hit something that isn't a known country
    for (int i = startRow; i < table.maxRows; i++) {
      final row = table.rows[i];
      if (row.isEmpty || row[0] == null) break;

      final countryName = row[0].toString().trim();
      
      // Stop condition: if it hits things like "CE/EC/EG Euro Area" or empty strings
      if (countryName.isEmpty || countryName.startsWith('CE/EC/EG') || countryName.contains('Euro Area')) {
        break;
      }

      // Column 0 is Country, Column 1 is Euro-super 95, Column 2 is Gas oil automobile (Diesel)
      if (row.length < 3) continue;

      final double gasoline = _parseDouble(row[1]);
      final double diesel = _parseDouble(row[2]);

      stats.add(EuStat(
        countryName: countryName,
        gasoline95Price: gasoline,
        dieselPrice: diesel,
      ));
    }

    return stats;
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      // Sometimes prices come as strings like "1.708,00" -> this is 1,708.00 per 1000L.
      // So we need to remove the dot (thousand separator) and change comma to dot, or handle it correctly.
      // Also maybe spaces inside strings.
      String cleaned = value.replaceAll('"', '').replaceAll(' ', '').trim();
      // If it has both dot and comma (e.g. 1.708,00), it implies dot is thousand separator, comma is decimal
      if (cleaned.contains('.') && cleaned.contains(',')) {
        cleaned = cleaned.replaceAll('.', '');
        cleaned = cleaned.replaceAll(',', '.');
      } else if (cleaned.contains(',')) {
        cleaned = cleaned.replaceAll(',', '.');
      }
      final double? parsed = double.tryParse(cleaned);
      if (parsed != null) {
        // EU stats usually report prices per 1000 Liters, so e.g. 1708.00 means 1.708 EUR/L
        // We need to check if the value is > 100, we divide by 1000
        if (parsed > 100) {
            return parsed / 1000.0;
        }
        return parsed;
      }
    }
    return 0.0;
  }
}
