import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/core/config/app_config.dart';
import 'package:untitled/data/services/storage_service.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/widgets/recipe_widgets.dart';
import 'package:untitled/screens/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _recentSearches = [];

  final List<String> _popularSearches = [
    'Nasi Lemak',
    'Laksa',
    'Rendang',
    'Kuih Onde-Onde',
    'Asam Pedas',
    'Teh Tarik',
    'Sarawak',
    'Kelantan',
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _focusNode.requestFocus(); // Auto focus search on entry
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadRecentSearches() {
    setState(() {
      _recentSearches = StorageService.instance.getSearchHistory();
    });
  }

  Future<void> _addSearchToHistory(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    final list = List<String>.from(_recentSearches);
    list.remove(cleanQuery); // Remove if exists to insert at first position
    list.insert(0, cleanQuery);

    if (list.length > 8) {
      list.removeLast(); // Keep top 8 recent searches
    }

    await StorageService.instance.saveSearchHistory(list);
    setState(() {
      _recentSearches = list;
    });
  }

  Future<void> _clearSearchHistory() async {
    await StorageService.instance.saveSearchHistory([]);
    setState(() {
      _recentSearches = [];
    });
  }

  void _submitSearch(String query) {
    _addSearchToHistory(query);
    Provider.of<RecipeViewModel>(context, listen: false).setSearchQuery(query);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = Provider.of<RecipeViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Clear search query on exit
            vm.setSearchQuery('');
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          // Search input field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: (val) {
                vm.setSearchQuery(val);
              },
              onSubmitted: _submitSearch,
              decoration: InputDecoration(
                hintText: 'Search recipe name, ingredients, state...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          vm.setSearchQuery('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: theme.cardTheme.color,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: theme.colorScheme.tertiary.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
              ),
            ),
          ),

          // Filter Options (Categories and States chips)
          _buildQuickFilterRow(vm),

          Expanded(
            child: vm.searchQuery.isEmpty &&
                    vm.selectedCategory.isEmpty &&
                    vm.selectedState.isEmpty
                ? _buildSearchSuggestions()
                : _buildSearchResults(vm),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilterRow(RecipeViewModel vm) {
    final theme = Theme.of(context);
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // Clear active filter indicator
          if (vm.selectedCategory.isNotEmpty || vm.selectedState.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: InputChip(
                label: const Text('Clear Filters'),
                onPressed: () => vm.clearFilters(),
                avatar: const Icon(Icons.close, size: 14),
              ),
            ),

          // Category filter picker menu
          PopupMenuButton<String>(
            onSelected: (cat) => vm.selectCategory(cat),
            itemBuilder: (context) {
              return AppConfig.categories.map((cat) {
                return PopupMenuItem(
                  value: cat,
                  child: Row(
                    children: [
                      if (vm.selectedCategory == cat)
                        const Icon(Icons.check, size: 16)
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      Text(cat),
                    ],
                  ),
                );
              }).toList();
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Chip(
                avatar: const Icon(Icons.restaurant_menu, size: 14),
                label: Text(vm.selectedCategory.isEmpty ? 'Category' : vm.selectedCategory),
                backgroundColor: vm.selectedCategory.isNotEmpty ? theme.colorScheme.primary : null,
                labelStyle: vm.selectedCategory.isNotEmpty ? const TextStyle(color: Colors.white) : null,
              ),
            ),
          ),

          // State filter picker menu
          PopupMenuButton<String>(
            onSelected: (state) => vm.selectState(state),
            itemBuilder: (context) {
              return AppConfig.states.map((state) {
                return PopupMenuItem(
                  value: state,
                  child: Row(
                    children: [
                      if (vm.selectedState == state)
                        const Icon(Icons.check, size: 16)
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      Text(state),
                    ],
                  ),
                );
              }).toList();
            },
            child: Chip(
              avatar: const Icon(Icons.location_on, size: 14),
              label: Text(vm.selectedState.isEmpty ? 'State' : vm.selectedState),
              backgroundColor: vm.selectedState.isNotEmpty ? theme.colorScheme.primary : null,
              labelStyle: vm.selectedState.isNotEmpty ? const TextStyle(color: Colors.white) : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recent Searches header + clear button
            if (_recentSearches.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Searches', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: _clearSearchHistory,
                    child: Text('Clear All', style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _recentSearches.map((query) {
                  return InputChip(
                    label: Text(query),
                    onPressed: () {
                      _searchController.text = query;
                      _submitSearch(query);
                    },
                    onDeleted: () async {
                      final list = List<String>.from(_recentSearches);
                      list.remove(query);
                      await StorageService.instance.saveSearchHistory(list);
                      setState(() {
                        _recentSearches = list;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],

            // Popular Searches section
            Text('Popular Heritage Searches', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _popularSearches.map((tag) {
                return ActionChip(
                  label: Text(tag),
                  onPressed: () {
                    _searchController.text = tag;
                    _submitSearch(tag);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults(RecipeViewModel vm) {
    final theme = Theme.of(context);
    final results = vm.filteredRecipes;

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: theme.colorScheme.primary.withOpacity(0.3)),
            const SizedBox(height: 16),
            const Text('No recipes match your criteria.'),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.75,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final recipe = results[index];
        return RecipeGridCard(
          recipe: recipe,
          onTap: () {
            _addSearchToHistory(recipe.title); // Save successful click to search history
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipe: recipe)),
            );
          },
          onFavoriteTap: () {
            vm.toggleFavoriteRecipe(recipe);
          },
        );
      },
    );
  }
}
