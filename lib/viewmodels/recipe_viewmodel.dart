import 'package:flutter/material.dart';
import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/data/repositories/recipe_repository.dart';

class RecipeViewModel extends ChangeNotifier {
  final RecipeRepository _repository;

  RecipeViewModel({RecipeRepository? repository})
      : _repository = repository ?? RecipeRepository();

  List<RecipeModel> _recipes = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isRemoteSource = false;

  // Search and Filter states
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedState = '';

  // Getters
  List<RecipeModel> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isRemoteSource => _isRemoteSource;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedState => _selectedState;

  // Filtered lists
  List<RecipeModel> get filteredRecipes {
    return _recipes.where((recipe) {
      final matchesSearch = _searchQuery.isEmpty ||
          recipe.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          recipe.ingredients.any((ing) => ing.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          recipe.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          recipe.state.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory.isEmpty ||
          recipe.category.toLowerCase() == _selectedCategory.toLowerCase();

      final matchesState = _selectedState.isEmpty ||
          recipe.state.toLowerCase() == _selectedState.toLowerCase();

      return matchesSearch && matchesCategory && matchesState;
    }).toList();
  }

  // Favorites List
  List<RecipeModel> get favoriteRecipes {
    return _recipes.where((r) => r.isFavorite).toList();
  }

  // Specialized collections
  RecipeModel? get recipeOfTheDay {
    if (_recipes.isEmpty) return null;
    // Derive a index based on the day of the year to keep it consistent for 24h
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % _recipes.length;
    return _recipes[index];
  }

  List<RecipeModel> get featuredRecipes {
    // Top 5 rated recipes
    final sorted = List<RecipeModel>.from(_recipes);
    sorted.sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(6).toList();
  }

  List<RecipeModel> get popularRecipes {
    // Recipes with rating >= 4.5
    return _recipes.where((r) => r.rating >= 4.5).take(10).toList();
  }

  List<RecipeModel> get newestRecipes {
    // Simply reverse order or take latest IDs
    return _recipes.reversed.take(10).toList();
  }

  // Fetch Action
  Future<void> loadRecipes({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getRecipes(forceRefresh: forceRefresh);
      _recipes = result.recipes;
      _isRemoteSource = result.isRemote;
      _errorMessage = result.errorMessage;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle Favorite Action
  Future<void> toggleFavoriteRecipe(RecipeModel recipe) async {
    try {
      final updatedList = await _repository.toggleFavorite(recipe);
      if (updatedList.isNotEmpty) {
        _recipes = updatedList;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to toggle favorite: $e');
    }
  }

  // Search & Filtering Modifiers
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category == _selectedCategory ? '' : category; // Toggle
    notifyListeners();
  }

  void selectState(String state) {
    _selectedState = state == _selectedState ? '' : state; // Toggle
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    _selectedState = '';
    notifyListeners();
  }
}
