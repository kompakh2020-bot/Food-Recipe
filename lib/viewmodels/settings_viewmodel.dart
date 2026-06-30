import 'package:flutter/material.dart';
import 'package:untitled/core/config/app_config.dart';
import 'package:untitled/data/services/storage_service.dart';

class SettingsViewModel extends ChangeNotifier {
  final StorageService _storageService;

  SettingsViewModel({StorageService? storageService})
      : _storageService = storageService ?? StorageService.instance {
    _loadSettings();
  }

  ThemeMode _themeMode = ThemeMode.light;
  String _spreadsheetId = AppConfig.defaultSpreadsheetId;
  String _apiKey = AppConfig.defaultApiKey;
  String _sheetName = AppConfig.defaultSheetName;

  ThemeMode get themeMode => _themeMode;
  String get spreadsheetId => _spreadsheetId;
  String get apiKey => _apiKey;
  String get sheetName => _sheetName;

  void _loadSettings() {
    // Load theme
    final savedTheme = _storageService.getThemeMode();
    if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (savedTheme == 'system') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }

    // Load sheet config
    final config = _storageService.getSpreadsheetConfig();
    _spreadsheetId = config['id'] ?? AppConfig.defaultSpreadsheetId;
    _apiKey = config['apiKey'] ?? AppConfig.defaultApiKey;
    _sheetName = config['sheetName'] ?? AppConfig.defaultSheetName;
  }

  // Update theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    String modeStr = 'light';
    if (mode == ThemeMode.dark) modeStr = 'dark';
    if (mode == ThemeMode.system) modeStr = 'system';
    
    await _storageService.saveThemeMode(modeStr);
    notifyListeners();
  }

  // Update Sheet configurations
  Future<void> updateSheetConfig(String id, String apiKey, String sheetName) async {
    _spreadsheetId = id.trim().isEmpty ? AppConfig.defaultSpreadsheetId : id.trim();
    _apiKey = apiKey.trim();
    _sheetName = sheetName.trim().isEmpty ? AppConfig.defaultSheetName : sheetName.trim();

    await _storageService.saveSpreadsheetConfig(_spreadsheetId, _apiKey, _sheetName);
    notifyListeners();
  }

  // Reset to default sheets config
  Future<void> resetSheetConfig() async {
    _spreadsheetId = AppConfig.defaultSpreadsheetId;
    _apiKey = AppConfig.defaultApiKey;
    _sheetName = AppConfig.defaultSheetName;

    await _storageService.saveSpreadsheetConfig(_spreadsheetId, _apiKey, _sheetName);
    notifyListeners();
  }
}
