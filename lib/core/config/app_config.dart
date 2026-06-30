class AppConfig {
  static const String appName = 'Malay Heritage Recipes';
  
  // Default Google Sheets Details
  // Users can customize this in the Settings screen, which overrides these defaults.
  static const String defaultSpreadsheetId = '13hP3fBw9m6D9C8xYnB_N-mB-U6z1Q4V5UvQ8z9YxXnY'; // Placeholder/Default
  static const String defaultApiKey = ''; // Optional API Key if using restricted sheets
  static const String defaultSheetName = 'Recipes';
  
  // Caching Keys
  static const String keyRecipesCache = 'cached_recipes';
  static const String keyFavoritesCache = 'cached_favorites';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keySpreadsheetId = 'user_spreadsheet_id';
  static const String keyApiKey = 'user_api_key';
  static const String keySheetName = 'user_sheet_name';
  static const String keySearchHistory = 'search_history';

  // Malaysian States & Territories
  static const List<String> states = [
    'Johor',
    'Kedah',
    'Kelantan',
    'Melaka',
    'Negeri Sembilan',
    'Pahang',
    'Penang',
    'Perak',
    'Perlis',
    'Sabah',
    'Sarawak',
    'Selangor',
    'Terengganu',
    'Kuala Lumpur',
    'Putrajaya',
    'Labuan',
  ];

  // Recipe Categories
  static const List<String> categories = [
    'Rice',
    'Noodles',
    'Chicken',
    'Beef',
    'Seafood',
    'Vegetables',
    'Soup',
    'Curry',
    'Sambal',
    'Desserts',
    'Traditional Kuih',
    'Drinks',
    'Festival Food',
    'Ramadan Recipes',
    'Snacks',
  ];
}
