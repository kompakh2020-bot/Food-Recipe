import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/widgets/recipe_widgets.dart';
import 'package:untitled/screens/detail_screen.dart';

class CategoryScreen extends StatelessWidget {
  final String title;
  final String? categoryFilter;
  final String? stateFilter;

  const CategoryScreen({
    super.key,
    required this.title,
    this.categoryFilter,
    this.stateFilter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = Provider.of<RecipeViewModel>(context);

    // Apply filtering based on constructor arguments or screen type
    List<RecipeModel> filteredList = vm.recipes;

    if (categoryFilter != null) {
      filteredList = filteredList
          .where((r) => r.category.toLowerCase() == categoryFilter!.toLowerCase())
          .toList();
    } else if (stateFilter != null) {
      filteredList = filteredList
          .where((r) => r.state.toLowerCase() == stateFilter!.toLowerCase())
          .toList();
    } else if (title == 'Featured Recipes') {
      filteredList = vm.featuredRecipes;
    } else if (title == 'Popular Recipes') {
      filteredList = vm.popularRecipes;
    } else if (title == 'Newest Recipes') {
      filteredList = vm.newestRecipes;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: filteredList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant, size: 64, color: theme.colorScheme.primary.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text(
                    'No recipes found',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final recipe = filteredList[index];
                  // Give varied height aspects to card items to show the staggered layout beautifully
                  final double heightMultiplier = index % 3 == 0 ? 250 : (index % 2 == 0 ? 220 : 200);

                  return SizedBox(
                    height: heightMultiplier,
                    child: RecipeGridCard(
                      recipe: recipe,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipe: recipe)),
                        );
                      },
                      onFavoriteTap: () {
                        vm.toggleFavoriteRecipe(recipe);
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
