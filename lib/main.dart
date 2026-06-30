import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/core/themes/heritage_theme.dart';
import 'package:untitled/data/services/storage_service.dart';
import 'package:untitled/viewmodels/recipe_viewmodel.dart';
import 'package:untitled/viewmodels/settings_viewmodel.dart';
import 'package:untitled/screens/home_screen.dart';
import 'package:untitled/screens/favorite_screen.dart';
import 'package:untitled/screens/settings_screen.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized before async work
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize offline caching service
  await StorageService.instance.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
        ChangeNotifierProvider(create: (_) => RecipeViewModel()),
      ],
      child: const MalayHeritageApp(),
    ),
  );
}

class MalayHeritageApp extends StatelessWidget {
  const MalayHeritageApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsViewModel>(context);

    return MaterialApp(
      title: 'Malay Heritage Recipes',
      debugShowCheckedModeBanner: false,
      theme: HeritageTheme.lightTheme,
      darkTheme: HeritageTheme.darkTheme,
      themeMode: settings.themeMode,
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    FavoriteScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
