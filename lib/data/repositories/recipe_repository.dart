import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/data/services/connectivity_service.dart';
import 'package:untitled/data/services/sheets_service.dart';
import 'package:untitled/data/services/storage_service.dart';
import 'package:untitled/utils/recipe_seeder.dart';

class RecipeRepository {
  final SheetsService _sheetsService;
  final StorageService _storageService;
  final ConnectivityService _connectivityService;

  RecipeRepository({
    SheetsService? sheetsService,
    StorageService? storageService,
    ConnectivityService? connectivityService,
  })  : _sheetsService = sheetsService ?? SheetsService(),
        _storageService = storageService ?? StorageService.instance,
        _connectivityService = connectivityService ?? ConnectivityService();

  /// Fetch recipes from Sheets or fallbacks.
  /// Returns a tuple of (recipes list, isFromRemote, errorMsg).
  Future<RecipeFetchResult> getRecipes({bool forceRefresh = false}) async {
    final bool hasInternet = await _connectivityService.isConnected;
    final Map<String, String> config = _storageService.getSpreadsheetConfig();
    
    final String spreadsheetId = config['id']!;
    final String apiKey = config['apiKey']!;
    final String sheetName = config['sheetName']!;

    // 1. If we have internet and force refresh, try to fetch from Sheets
    if (hasInternet && (forceRefresh || _storageService.getCachedRecipes() == null)) {
      try {
        final List<RecipeModel> remoteRecipes = await _sheetsService.fetchRecipes(
          spreadsheetId: spreadsheetId,
          sheetName: sheetName,
          apiKey: apiKey,
        );

        if (remoteRecipes.isNotEmpty) {
          // Sync favorites state from local storage to remote results
          final Set<String> favoriteIds = _storageService.getFavorites();
          final List<RecipeModel> syncedRecipes = remoteRecipes.map((recipe) {
            return recipe.copyWith(isFavorite: favoriteIds.contains(recipe.id));
          }).toList();

          // Cache locally
          await _storageService.cacheRecipes(syncedRecipes);
          return RecipeFetchResult(recipes: syncedRecipes, isRemote: true);
        }
      } catch (e) {
        // Fallback to cache if remote fails
        final List<RecipeModel>? cached = _storageService.getCachedRecipes();
        if (cached != null && cached.isNotEmpty) {
          return RecipeFetchResult(
            recipes: _applyFavorites(cached),
            isRemote: false,
            errorMessage: 'Failed to sync with Google Sheets. Displaying offline data. ($e)',
          );
        }
      }
    }

    // 2. Load from local cache
    final List<RecipeModel>? cached = _storageService.getCachedRecipes();
    if (cached != null && cached.isNotEmpty) {
      return RecipeFetchResult(
        recipes: _applyFavorites(cached),
        isRemote: false,
        errorMessage: hasInternet ? null : 'Offline Mode. Displaying cached recipes.',
      );
    }

    // 3. First time launch, no cache and potentially no internet, seed local data
    final List<Map<String, dynamic>> rawSeed = RecipeSeeder.getSeedRecipes();
    final List<RecipeModel> seededRecipes = rawSeed.map((json) => RecipeModel.fromJson(json)).toList();

    // Cache seeded recipes
    await _storageService.cacheRecipes(seededRecipes);
    return RecipeFetchResult(
      recipes: _applyFavorites(seededRecipes),
      isRemote: false,
      errorMessage: hasInternet 
          ? 'Synchronizing with Google Sheets failed. Showing preloaded heritage recipes.' 
          : 'First-time setup offline. Displaying preloaded heritage recipes.',
    );
  }

  /// Syncs favorite status based on local storage
  List<RecipeModel> _applyFavorites(List<RecipeModel> recipes) {
    final Set<String> favoriteIds = _storageService.getFavorites();
    return recipes.map((recipe) {
      return recipe.copyWith(isFavorite: favoriteIds.contains(recipe.id));
    }).toList();
  }

  // --- Favorite Operations ---

  Future<List<RecipeModel>> toggleFavorite(RecipeModel recipe) async {
    final Set<String> favoriteIds = _storageService.getFavorites();
    final bool newFavoriteState = !recipe.isFavorite;

    if (newFavoriteState) {
      favoriteIds.add(recipe.id);
    } else {
      favoriteIds.remove(recipe.id);
    }

    await _storageService.saveFavorites(favoriteIds);

    // Also update the cached recipes list with this favorite state
    final List<RecipeModel>? cached = _storageService.getCachedRecipes();
    if (cached != null) {
      final updatedList = cached.map((r) {
        if (r.id == recipe.id) {
          return r.copyWith(isFavorite: newFavoriteState);
        }
        return r;
      }).toList();
      await _storageService.cacheRecipes(updatedList);
      return _applyFavorites(updatedList);
    }
    
    return [];
  }

  Set<String> getFavoriteIds() {
    return _storageService.getFavorites();
  }
}

class RecipeFetchResult {
  final List<RecipeModel> recipes;
  final bool isRemote;
  final String? errorMessage;

  RecipeFetchResult({
    required this.recipes,
    required this.isRemote,
    this.errorMessage,
  });
}
