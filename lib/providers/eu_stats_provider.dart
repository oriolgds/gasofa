import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:spreadsheet_decoder/spreadsheet_decoder.dart';
import '../models/eu_stat.dart';
import '../services/database_service.dart';

class EuStatsProvider with ChangeNotifier {
  static const String _withTaxesUrl =
      'https://energy.ec.europa.eu/document/download/264c2d0f-f161-4ea3-a777-78faae59bea0_en?filename=Weekly%20Oil%20Bulletin%20Weekly%20prices%20with%20Taxes%20-%202024-02-19.xlsx';
  static const String _withoutTaxesUrl =
      'https://energy.ec.europa.eu/document/download/78311f92-68f8-4b82-b5cf-1293beeaae77_en?filename=Weekly%20Oil%20Bulletin%20Weekly%20prices%20without%20taxes%20-%202024-02-19.xlsx';

  List<EuStat> _statsWithTaxes = [];
  List<EuStat> _statsWithoutTaxes = [];
  bool _isLoading = false;
  String? _error;
  String? _reportDate;

  List<EuStat> get statsWithTaxes => _statsWithTaxes;
  List<EuStat> get statsWithoutTaxes => _statsWithoutTaxes;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get reportDate => _reportDate;

  EuStatsProvider() {
    fetchData();
  }

  Future<void> fetchData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Load from Cache first
      final db = DatabaseService();
      final cachedWithTaxes = await db.getEuStats(true);
      final cachedWithoutTaxes = await db.getEuStats(false);

      if (cachedWithTaxes.isNotEmpty && cachedWithoutTaxes.isNotEmpty) {
        _statsWithTaxes = cachedWithTaxes;
        _statsWithoutTaxes = cachedWithoutTaxes;
        _reportDate = cachedWithTaxes.first.reportDate;
        _isLoading = false;
        notifyListeners();
      }

      // 2. Fetch from Network
      final dataWithTaxes = await _fetchAndParse(_withTaxesUrl, true);
      final dataWithoutTaxes = await _fetchAndParse(_withoutTaxesUrl, false);

      _statsWithTaxes = dataWithTaxes.$1;
      _reportDate = dataWithTaxes.$2;
      _statsWithoutTaxes = dataWithoutTaxes.$1;

      // 3. Save to Cache
      final combinedStats = <EuStat>[..._statsWithTaxes, ..._statsWithoutTaxes];
      await db.saveEuStats(combinedStats);
    } catch (e) {
      if (_statsWithTaxes.isEmpty) {
        _error = 'Error al cargar las estadísticas de la UE: $e';
      }
      if (kDebugMode) {
        debugPrint('Network fetch failed, used cache. Error: $e');
      }
    } finally {
      if (_isLoading) {
        _isLoading = false;
        notifyListeners();
      } else {
        notifyListeners(); // Force UI update if network data arrived later
      }
    }
  }

  Future<(List<EuStat>, String?)> _fetchAndParse(
    String url,
    bool hasTaxes,
  ) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Failed to load data from $url');
    }

    final bytes = response.bodyBytes;
    final decoder = SpreadsheetDecoder.decodeBytes(bytes);
    final stats = <EuStat>[];
    String? reportDate;

    // Read the first table
    if (decoder.tables.keys.isEmpty) return (stats, reportDate);
    final sheet = decoder.tables.keys.first;
    final table = decoder.tables[sheet]!;

    // Extract the date from row 1 (the row that says 1000 l)
    if (table.maxRows > 1) {
      final dynamic dateCell = table.rows[1][0];
      if (dateCell is num) {
        // Excel stores dates as days since Dec 30, 1899
        final date = DateTime(
          1899,
          12,
          30,
        ).add(Duration(days: dateCell.toInt()));
        reportDate =
            '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      } else if (dateCell is String && dateCell.isNotEmpty) {
        reportDate = dateCell.toString().trim();
      }
    }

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

      // Skip empty country names but don't break yet
      if (countryName.isEmpty) continue;

      // Stop condition: if it hits things like "CE/EC/EG Euro Area" or summary markers
      if (countryName.startsWith('CE/EC/EG') ||
          countryName.contains('Euro Area')) {
        break;
      }

      // Column 0 is Country, Column 1 is Euro-super 95, Column 2 is Gas oil automobile (Diesel)
      if (row.length < 3) continue;

      final double gasoline = _parseDouble(row[1]);
      final double diesel = _parseDouble(row[2]);

      // print('Parsed country: $countryName');
      stats.add(
        EuStat(
          countryName: countryName,
          gasoline95Price: gasoline,
          dieselPrice: diesel,
          hasTaxes: hasTaxes,
          reportDate: reportDate ?? '',
        ),
      );
    }

    return (stats, reportDate);
  }

  static final RegExp _cleanupRegex = RegExp(r'["\s]');

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;

    double parsed = 0.0;
    if (value is num) {
      parsed = value.toDouble();
    } else if (value is String) {
      String cleaned = value.replaceAll(_cleanupRegex, '');
      if (cleaned.contains('.') && cleaned.contains(',')) {
        cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else if (cleaned.contains(',')) {
        cleaned = cleaned.replaceAll(',', '.');
      }
      parsed = double.tryParse(cleaned) ?? 0.0;
    }

    // EU stats usually report prices per 1000 Liters.
    // We want the price per 1 Liter, so we divide by 1000.
    if (parsed > 100) {
      parsed = parsed / 1000.0;
    }
    return parsed;
  }
}
