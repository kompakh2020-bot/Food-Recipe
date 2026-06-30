import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:untitled/core/config/app_config.dart';
import 'package:untitled/core/themes/heritage_theme.dart';
import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/widgets/heritage_patterns.dart';
import 'package:untitled/widgets/recipe_widgets.dart';
import 'package:untitled/screens/detail_screen.dart';
import 'package:untitled/screens/category_screen.dart';
import 'package:untitled/screens/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initial recipes fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RecipeViewModel>(context, listen: false).loadRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Consumer<RecipeViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading && vm.recipes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => vm.loadRecipes(forceRefresh: true),
            color: HeritageTheme.burgundy,
            backgroundColor: Colors.white,
            child: CustomScrollView(
              slivers: [
                // Beautiful Illustrated Banner App Bar
                SliverAppBar(
                  expandedHeight: 280.0,
                  floating: false,
                  pinned: true,
                  backgroundColor: isDark ? HeritageTheme.charcoal : HeritageTheme.coconutCream,
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'MALAY HERITAGE',
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                      ),
                    ),
                    centerTitle: true,
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Batik Background
                        const BatikContainer(
                          child: SizedBox.expand(),
                        ),
                        // Decorative traditional village landscape / ornaments
                        Positioned(
                          right: -50,
                          bottom: -20,
                          child: SizedBox(
                            width: 250,
                            height: 250,
                            child: CustomPaint(
                              painter: WauBulanPainter(
                                color: theme.colorScheme.tertiary.withOpacity(0.12),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -30,
                          top: 40,
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: CustomPaint(
                              painter: BungaRayaPainter(
                                color: HeritageTheme.burgundy.withOpacity(0.08),
                              ),
                            ),
                          ),
                        ),
                        // Header Content
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  'Selamat Datang',
                                  style: theme.textTheme.displayMedium?.copyWith(
                                    fontSize: 32,
                                    color: isDark ? HeritageTheme.royalGold : HeritageTheme.burgundy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Explore the authentic culinary heritage of Malaysia',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 50), // Spacer for search bar anchor
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Main body contents
                SliverList(
                  delegate: SliverChildListDelegate([
                    // Offline alert if loading failed
                    if (vm.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.wifi_off, color: theme.colorScheme.error),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  vm.errorMessage!,
                                  style: TextStyle(color: theme.colorScheme.onErrorContainer, fontSize: 13),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh, size: 20),
                                onPressed: () => vm.loadRecipes(),
                              )
                            ],
                          ),
                        ),
                      ),

                    // Search Anchor Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SearchScreen()),
                          );
                        },
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          borderRadius: BorderRadius.circular(30),
                          opacity: 0.15,
                          child: Row(
                            children: [
                              Icon(Icons.search, color: theme.colorScheme.primary),
                              const SizedBox(width: 12),
                              Text(
                                'Search name, ingredient, state...',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                              const Spacer(),
                              Icon(Icons.tune, color: theme.colorScheme.primary),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Categories section
                    _buildSectionHeader(context, 'Recipe Categories', () {}),
                    _buildCategoryRow(context),

                    // Recipe of the Day
                    if (vm.recipeOfTheDay != null) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Recipe of the Day',
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildRecipeOfTheDay(context, vm.recipeOfTheDay!),
                    ],

                    // Featured Recipes
                    if (vm.featuredRecipes.isNotEmpty) ...[
                      _buildSectionHeader(context, 'Featured Recipes', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CategoryScreen(title: 'Featured Recipes'),
                          ),
                        );
                      }),
                      _buildRecipeHorizontalList(context, vm.featuredRecipes),
                    ],

                    // Popular Recipes
                    if (vm.popularRecipes.isNotEmpty) ...[
                      _buildSectionHeader(context, 'Popular Recipes', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CategoryScreen(title: 'Popular Recipes'),
                          ),
                        );
                      }),
                      _buildRecipeHorizontalList(context, vm.popularRecipes),
                    ],

                    // Newest Recipes
                    if (vm.newestRecipes.isNotEmpty) ...[
                      _buildSectionHeader(context, 'Newest Recipes', () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CategoryScreen(title: 'Newest Recipes'),
                          ),
                        );
                      }),
                      _buildRecipeHorizontalList(context, vm.newestRecipes),
                    ],

                    // State Explorer
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'State Explorer',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Discover traditional culinary specialties by state',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStateGrid(context),

                    const SizedBox(height: 40),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onSeeAll) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: onSeeAll,
            child: Text(
              'See All',
              style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context) {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppConfig.categories.length,
        itemBuilder: (context, index) {
          final cat = AppConfig.categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ActionChip(
              label: Text(cat),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryScreen(
                      title: '$cat Recipes',
                      categoryFilter: cat,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecipeOfTheDay(BuildContext context, RecipeModel recipe) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipe: recipe)),
          );
        },
        child: TraditionalBorderContainer(
          padding: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: CachedNetworkImage(
                      imageUrl: recipe.imageUrl,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: HeritageTheme.royalGold,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'TODAY\'S PICK',
                        style: TextStyle(
                          color: HeritageTheme.charcoal,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Text(
                        recipe.title,
                        style: const TextStyle(
                          fontFamily: 'Playfair Display',
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildBadge(context, Icons.location_on, recipe.state),
                        const SizedBox(width: 12),
                        _buildBadge(context, Icons.speed, recipe.difficulty),
                        const SizedBox(width: 12),
                        _buildBadge(context, Icons.star, '${recipe.rating} Rating', color: HeritageTheme.royalGold),
                        const Spacer(),
                        CircleAvatar(
                          backgroundColor: theme.colorScheme.primary,
                          radius: 18,
                          child: const Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(BuildContext context, IconData icon, String text, {Color? color}) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 14, color: color ?? theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildRecipeHorizontalList(BuildContext context, List<RecipeModel> list) {
    final vm = Provider.of<RecipeViewModel>(context, listen: false);

    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final recipe = list[index];
          return Container(
            width: 180,
            margin: const EdgeInsets.only(right: 12),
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
    );
  }

  Widget _buildStateGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.2,
      ),
      itemCount: AppConfig.states.length,
      itemBuilder: (context, index) {
        final stateName = AppConfig.states[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CategoryScreen(
                  title: '$stateName Heritage Recipes',
                  stateFilter: stateName,
                ),
              ),
            );
          },
          child: GlassCard(
            padding: const EdgeInsets.all(8),
            borderRadius: BorderRadius.circular(15),
            color: Colors.white,
            opacity: 0.25,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: HeritageTheme.burgundy.withOpacity(0.1),
                  child: Text(
                    stateName.substring(0, min(2, stateName.length)).toUpperCase(),
                    style: const TextStyle(
                      color: HeritageTheme.burgundy,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    stateName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Playfair Display',
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int min(int a, int b) => a < b ? a : b;
}
