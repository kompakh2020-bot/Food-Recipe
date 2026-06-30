import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:untitled/data/models/recipe_model.dart';

class SheetsService {
  final http.Client _client;

  SheetsService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetch recipes from Google Sheets.
  /// First attempts Google Sheets v4 API if apiKey is provided,
  /// otherwise falls back to public CSV export.
  Future<List<RecipeModel>> fetchRecipes({
    required String spreadsheetId,
    required String sheetName,
    String? apiKey,
  }) async {
    try {
      if (apiKey != null && apiKey.trim().isNotEmpty) {
        return await _fetchViaRestApi(spreadsheetId, sheetName, apiKey);
      } else {
        return await _fetchViaCsvExport(spreadsheetId, sheetName);
      }
    } catch (e) {
      // Re-throw to let Repository handle it (e.g. load cache)
      throw Exception('SheetsService failed: $e');
    }
  }

  /// Fetch using Official Google Sheets v4 REST API
  Future<List<RecipeModel>> _fetchViaRestApi(
    String spreadsheetId,
    String sheetName,
    String apiKey,
  ) async {
    final encodedSheetName = Uri.encodeComponent(sheetName);
    final url = Uri.parse(
      'https://sheets.googleapis.com/v4/spreadsheets/$spreadsheetId/values/$encodedSheetName!A1:Z1000?key=$apiKey',
    );

    final response = await _client.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed REST API call (Code ${response.statusCode}): ${response.body}');
    }

    final data = json.decode(response.body);
    final List<dynamic>? rows = data['values'];

    if (rows == null || rows.isEmpty) {
      throw Exception('No values found in the spreadsheet.');
    }

    // Extract headers (first row)
    final List<String> headers = List<String>.from(rows[0].map((e) => e.toString().trim()));
    final List<RecipeModel> recipes = [];

    // Parse data rows
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.isEmpty || row[0].toString().trim().isEmpty) continue;
      recipes.add(RecipeModel.fromSheetsRow(row, headers));
    }

    return recipes;
  }

  /// Fetch using public CSV Export link (No API Key required)
  Future<List<RecipeModel>> _fetchViaCsvExport(
    String spreadsheetId,
    String sheetName,
  ) async {
    final encodedSheetName = Uri.encodeComponent(sheetName);
    final url = Uri.parse(
      'https://docs.google.com/spreadsheets/d/$spreadsheetId/export?format=csv&sheet=$encodedSheetName',
    );

    final response = await _client.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed CSV download (Code ${response.statusCode})');
    }

    final csvContent = utf8.decode(response.bodyBytes);
    final rows = _parseCsv(csvContent);

    if (rows.isEmpty) {
      throw Exception('CSV spreadsheet was empty.');
    }

    // Extract headers
    final List<String> headers = rows[0].map((e) => e.trim()).toList();
    final List<RecipeModel> recipes = [];

    // Parse data rows
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.isEmpty || row[0].trim().isEmpty) continue;
      recipes.add(RecipeModel.fromSheetsRow(row, headers));
    }

    return recipes;
  }

  /// Custom CSV parser in Dart to handle escaping, quotes and fields correctly.
  List<List<String>> _parseCsv(String csvContent) {
    final List<List<String>> rows = [];
    List<String> currentRow = [];
    final StringBuffer cellValue = StringBuffer();
    bool inQuotes = false;

    // Standardize line endings to \n
    final cleanContent = csvContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    for (int i = 0; i < cleanContent.length; i++) {
      final char = cleanContent[i];

      if (inQuotes) {
        if (char == '"') {
          // Double quote inside quotes escapes to a single double-quote
          if (i + 1 < cleanContent.length && cleanContent[i + 1] == '"') {
            cellValue.write('"');
            i++; // skip next quote
          } else {
            inQuotes = false;
          }
        } else {
          cellValue.write(char);
        }
      } else {
        if (char == '"') {
          inQuotes = true;
        } else if (char == ',') {
          currentRow.add(cellValue.toString());
          cellValue.clear();
        } else if (char == '\n') {
          currentRow.add(cellValue.toString());
          cellValue.clear();
          rows.add(currentRow);
          currentRow = [];
        } else {
          cellValue.write(char);
        }
      }
    }

    // Add trailing row/cell if present
    if (cellValue.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(cellValue.toString());
      rows.add(currentRow);
    }

    return rows;
  }
}
