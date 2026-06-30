import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled/core/config/app_config.dart';
import 'package:untitled/data/models/recipe_model.dart';

class StorageService {
  late SharedPreferences _prefs;

  // Private constructor
  StorageService._();

  // Singleton instance
  static final StorageService instance = StorageService._();

  /// Initialize SharedPreferences. Must be called in main before running app.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- Recipes Caching ---

  Future<bool> cacheRecipes(List<RecipeModel> recipes) async {
    final List<Map<String, dynamic>> jsonList = recipes.map((r) => r.toJson()).toList();
    final String jsonStr = json.encode(jsonList);
    return await _prefs.setString(AppConfig.keyRecipesCache, jsonStr);
  }

  List<RecipeModel>? getCachedRecipes() {
    final String? jsonStr = _prefs.getString(AppConfig.keyRecipesCache);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final List<dynamic> jsonList = json.decode(jsonStr);
      return jsonList.map((item) => RecipeModel.fromJson(item)).toList();
    } catch (_) {
      return null;
    }
  }

  // --- Offline Favorites ---

  Future<bool> saveFavorites(Set<String> favoriteIds) async {
    return await _prefs.setStringList(AppConfig.keyFavoritesCache, favoriteIds.toList());
  }

  Set<String> getFavorites() {
    final List<String>? list = _prefs.getStringList(AppConfig.keyFavoritesCache);
    return list?.toSet() ?? {};
  }

  // --- Google Sheets Credentials config ---

  Future<void> saveSpreadsheetConfig(String id, String apiKey, String sheetName) async {
    await _prefs.setString(AppConfig.keySpreadsheetId, id);
    await _prefs.setString(AppConfig.keyApiKey, apiKey);
    await _prefs.setString(AppConfig.keySheetName, sheetName);
  }

  Map<String, String> getSpreadsheetConfig() {
    return {
      'id': _prefs.getString(AppConfig.keySpreadsheetId) ?? AppConfig.defaultSpreadsheetId,
      'apiKey': _prefs.getString(AppConfig.keyApiKey) ?? AppConfig.defaultApiKey,
      'sheetName': _prefs.getString(AppConfig.keySheetName) ?? AppConfig.defaultSheetName,
    };
  }

  // --- Theme Mode ---

  Future<bool> saveThemeMode(String mode) async {
    return await _prefs.setString(AppConfig.keyThemeMode, mode);
  }

  String getThemeMode() {
    return _prefs.getString(AppConfig.keyThemeMode) ?? 'light'; // default to light
  }

  // --- Search History ---

  Future<bool> saveSearchHistory(List<String> history) async {
    return await _prefs.setStringList(AppConfig.keySearchHistory, history);
  }

  List<String> getSearchHistory() {
    return _prefs.getStringList(AppConfig.keySearchHistory) ?? [];
  }
}
