import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:untitled/core/themes/heritage_theme.dart';
import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/widgets/heritage_patterns.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeModel recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<String, bool> _checkedIngredients = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    for (var ingredient in widget.recipe.ingredients) {
      _checkedIngredients[ingredient] = false;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shareRecipe() {
    final String text = '''
Check out this authentic Malay Recipe from ${widget.recipe.state}!
🍳 ${widget.recipe.title} (${widget.recipe.category})
"${widget.recipe.subtitle}"

Prep Time: ${widget.recipe.prepTime} | Cook Time: ${widget.recipe.cookTime}

Ingredients:
${widget.recipe.ingredients.map((ing) => '- $ing').join('\n')}

Instructions:
${widget.recipe.instructions.map((step) => step).join('\n')}

Shared via Malay Heritage Recipes Malaysia App.
''';
    Share.share(text, subject: 'Authentic Malay Recipe: ${widget.recipe.title}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = Provider.of<RecipeViewModel>(context);
    
    // Find the latest state of the recipe from viewmodel (to handle favorite toggle immediately)
    final recipe = vm.recipes.firstWhere((r) => r.id == widget.recipe.id, orElse: () => widget.recipe);

    // Filter related recipes (same category, excluding current recipe)
    final relatedRecipes = vm.recipes
        .where((r) => r.category == recipe.category && r.id != recipe.id)
        .take(5)
        .toList();

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: 320.0,
              floating: false,
              pinned: true,
              actions: [
                IconButton(
                  icon: Icon(
                    recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: recipe.isFavorite ? Colors.red : Colors.white,
                  ),
                  onPressed: () => vm.toggleFavoriteRecipe(recipe),
                ),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: _shareRecipe,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  recipe.title,
                  style: const TextStyle(
                    fontFamily: 'Playfair Display',
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(color: Colors.black45, offset: Offset(0, 1), blurRadius: 4),
                    ],
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'recipe_image_${recipe.id}',
                      child: CachedNetworkImage(
                        imageUrl: recipe.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black54, Colors.transparent, Colors.black87],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subtitle
                Text(
                  recipe.subtitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 12),

                // Specs list (State, Difficulty, Times, Servings)
                _buildSpecsRow(theme, recipe),
                const SizedBox(height: 16),

                const SongketDivider(),
                const SizedBox(height: 16),

                // Gallery Carousel
                if (recipe.gallery.isNotEmpty) ...[
                  Text('Recipe Gallery', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  CarouselSlider(
                    options: CarouselOptions(
                      height: 180.0,
                      enlargeCenterPage: true,
                      autoPlay: true,
                      aspectRatio: 16 / 9,
                      autoPlayCurve: Curves.fastOutSlowIn,
                      enableInfiniteScroll: true,
                      autoPlayAnimationDuration: const Duration(milliseconds: 800),
                      viewportFraction: 0.8,
                    ),
                    items: recipe.gallery.map((url) {
                      return Builder(
                        builder: (BuildContext context) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: CachedNetworkImage(
                              imageUrl: url,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(color: Colors.black12),
                              errorWidget: (context, url, e) => Container(color: Colors.black12, child: const Icon(Icons.broken_image)),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // Tab Bar for Story, Culture, and Nutrition
                TabBar(
                  controller: _tabController,
                  labelColor: theme.colorScheme.primary,
                  unselectedLabelColor: theme.colorScheme.onSurface.withOpacity(0.6),
                  indicatorColor: theme.colorScheme.tertiary,
                  tabs: const [
                    Tab(text: 'History'),
                    Tab(text: 'Culture'),
                    Tab(text: 'Nutrition'),
                  ],
                ),
                SizedBox(
                  height: 160,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: SingleChildScrollView(
                          child: Text(
                            recipe.history.isNotEmpty ? recipe.history : 'No historical data available for this recipe.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: SingleChildScrollView(
                          child: Text(
                            recipe.culture.isNotEmpty ? recipe.culture : 'No cultural context details available.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: SingleChildScrollView(
                          child: _buildNutritionTable(theme, recipe.nutrition),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Interactive Ingredients checklist
                Text('Ingredients Checklist', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Tick ingredients you have ready in your kitchen:',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6)),
                ),
                const SizedBox(height: 12),
                TraditionalBorderContainer(
                  padding: 8.0,
                  child: Column(
                    children: recipe.ingredients.map((ing) {
                      return CheckboxListTile(
                        title: Text(
                          ing,
                          style: TextStyle(
                            decoration: _checkedIngredients[ing] == true
                                ? TextDecoration.lineThrough
                                : null,
                            color: _checkedIngredients[ing] == true
                                ? theme.colorScheme.onSurface.withOpacity(0.4)
                                : null,
                          ),
                        ),
                        value: _checkedIngredients[ing],
                        activeColor: theme.colorScheme.primary,
                        onChanged: (bool? val) {
                          setState(() {
                            _checkedIngredients[ing] = val ?? false;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // Cooking Steps
                Text('Cooking Instructions', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Column(
                  children: List.generate(recipe.instructions.length, (index) {
                    final step = recipe.instructions[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: theme.colorScheme.primary,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              step,
                              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

                // Cooking Tips
                if (recipe.tips.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: HeritageTheme.royalGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: HeritageTheme.royalGold.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb, color: HeritageTheme.royalGold.withAlpha(200)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chef\'s Tip',
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(recipe.tips, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Related Recipes
                if (relatedRecipes.isNotEmpty) ...[
                  Text('Related Heritage Recipes', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: relatedRecipes.length,
                      itemBuilder: (context, index) {
                        final rel = relatedRecipes[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipe: rel)),
                            );
                          },
                          child: Container(
                            width: 140,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: rel.imageUrl,
                                    fit: BoxFit.cover,
                                  ),
                                  Container(
                                    color: Colors.black.withOpacity(0.4),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    left: 8,
                                    right: 8,
                                    child: Text(
                                      rel.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecsRow(ThemeData theme, RecipeModel recipe) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildSpecItem(theme, Icons.location_on, 'Origin', recipe.state),
          _buildVerticalSeparator(theme),
          _buildSpecItem(theme, Icons.restaurant_menu, 'Category', recipe.category),
          _buildVerticalSeparator(theme),
          _buildSpecItem(theme, Icons.speed, 'Difficulty', recipe.difficulty),
          _buildVerticalSeparator(theme),
          _buildSpecItem(theme, Icons.hourglass_top, 'Prep', recipe.prepTime),
          _buildVerticalSeparator(theme),
          _buildSpecItem(theme, Icons.soup_kitchen, 'Cook', recipe.cookTime),
          _buildVerticalSeparator(theme),
          _buildSpecItem(theme, Icons.people, 'Serves', recipe.servings),
        ],
      ),
    );
  }

  Widget _buildSpecItem(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: theme.colorScheme.onSurface.withOpacity(0.5)),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalSeparator(ThemeData theme) {
    return Container(
      width: 1,
      height: 35,
      color: theme.colorScheme.onSurface.withOpacity(0.12),
    );
  }

  Widget _buildNutritionTable(ThemeData theme, Map<String, String> nutrition) {
    if (nutrition.isEmpty) {
      return const Text('Nutrition data not specified.');
    }
    return Table(
      border: TableBorder.all(color: theme.colorScheme.onSurface.withOpacity(0.1), width: 1, borderRadius: BorderRadius.circular(8)),
      children: nutrition.entries.map((entry) {
        return TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(entry.value),
            ),
          ],
        );
      }).toList(),
    );
  }
}
