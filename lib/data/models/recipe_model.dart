class RecipeModel {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String category;
  final String state;
  final String difficulty;
  final String prepTime;
  final String cookTime;
  final String servings;
  final List<String> ingredients;
  final List<String> instructions;
  final String tips;
  final String history;
  final String culture;
  final Map<String, String> nutrition;
  final String imageUrl;
  final List<String> gallery;
  final String videoUrl;
  final bool isFavorite;
  final double rating;

  RecipeModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.category,
    required this.state,
    required this.difficulty,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.ingredients,
    required this.instructions,
    required this.tips,
    required this.history,
    required this.culture,
    required this.nutrition,
    required this.imageUrl,
    required this.gallery,
    required this.videoUrl,
    this.isFavorite = false,
    required this.rating,
  });

  // Copy with method to toggle favorite or alter properties
  RecipeModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? category,
    String? state,
    String? difficulty,
    String? prepTime,
    String? cookTime,
    String? servings,
    List<String>? ingredients,
    List<String>? instructions,
    String? tips,
    String? history,
    String? culture,
    Map<String, String>? nutrition,
    String? imageUrl,
    List<String>? gallery,
    String? videoUrl,
    bool? isFavorite,
    double? rating,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      category: category ?? this.category,
      state: state ?? this.state,
      difficulty: difficulty ?? this.difficulty,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      tips: tips ?? this.tips,
      history: history ?? this.history,
      culture: culture ?? this.culture,
      nutrition: nutrition ?? this.nutrition,
      imageUrl: imageUrl ?? this.imageUrl,
      gallery: gallery ?? this.gallery,
      videoUrl: videoUrl ?? this.videoUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      rating: rating ?? this.rating,
    );
  }

  // Parse from Standard JSON map (for local cache or direct API maps)
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      difficulty: json['difficulty']?.toString() ?? '',
      prepTime: json['prep_time']?.toString() ?? '',
      cookTime: json['cook_time']?.toString() ?? '',
      servings: json['servings']?.toString() ?? '',
      ingredients: json['ingredients'] is List
          ? List<String>.from(json['ingredients'])
          : _splitString(json['ingredients']?.toString()),
      instructions: json['instructions'] is List
          ? List<String>.from(json['instructions'])
          : _splitString(json['instructions']?.toString()),
      tips: json['tips']?.toString() ?? '',
      history: json['history']?.toString() ?? '',
      culture: json['culture']?.toString() ?? '',
      nutrition: json['nutrition'] is Map
          ? Map<String, String>.from(json['nutrition'])
          : _parseNutritionString(json['nutrition']?.toString()),
      imageUrl: json['image_url']?.toString() ?? '',
      gallery: _buildGalleryList(json),
      videoUrl: json['video_url']?.toString() ?? '',
      isFavorite: json['favorite'] == true || json['favorite']?.toString().toLowerCase() == 'true',
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
    );
  }

  // Convert to Standard JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'category': category,
      'state': state,
      'difficulty': difficulty,
      'prep_time': prepTime,
      'cook_time': cookTime,
      'servings': servings,
      'ingredients': ingredients,
      'instructions': instructions,
      'tips': tips,
      'history': history,
      'culture': culture,
      'nutrition': nutrition,
      'image_url': imageUrl,
      'gallery_1': gallery.isNotEmpty ? gallery[0] : '',
      'gallery_2': gallery.length > 1 ? gallery[1] : '',
      'gallery_3': gallery.length > 2 ? gallery[2] : '',
      'video_url': videoUrl,
      'favorite': isFavorite,
      'rating': rating,
    };
  }

  // Parse from Google Sheets Raw Row (List of cells)
  factory RecipeModel.fromSheetsRow(List<dynamic> row, List<String> headers) {
    String getValue(String headerName) {
      final index = headers.indexOf(headerName);
      if (index != -1 && index < row.length) {
        return row[index]?.toString().trim() ?? '';
      }
      return '';
    }

    final id = getValue('id');
    final title = getValue('title');
    final subtitle = getValue('subtitle');
    final description = getValue('description');
    final category = getValue('category');
    final state = getValue('state');
    final difficulty = getValue('difficulty');
    final prepTime = getValue('prep_time');
    final cookTime = getValue('cook_time');
    final servings = getValue('servings');
    
    final rawIngredients = getValue('ingredients');
    final ingredients = _splitString(rawIngredients);

    final rawInstructions = getValue('instructions');
    final instructions = _splitString(rawInstructions);

    final tips = getValue('tips');
    final history = getValue('history');
    final culture = getValue('culture');
    
    final rawNutrition = getValue('nutrition');
    final nutrition = _parseNutritionString(rawNutrition);

    final imageUrl = getValue('image_url');
    final gallery1 = getValue('gallery_1');
    final gallery2 = getValue('gallery_2');
    final gallery3 = getValue('gallery_3');
    final gallery = [gallery1, gallery2, gallery3].where((g) => g.isNotEmpty).toList();

    final videoUrl = getValue('video_url');
    final rawFavorite = getValue('favorite');
    final isFavorite = rawFavorite.toLowerCase() == 'true' || rawFavorite == '1';

    final rawRating = getValue('rating');
    final rating = double.tryParse(rawRating) ?? 5.0;

    return RecipeModel(
      id: id,
      title: title,
      subtitle: subtitle,
      description: description,
      category: category,
      state: state,
      difficulty: difficulty,
      prepTime: prepTime,
      cookTime: cookTime,
      servings: servings,
      ingredients: ingredients,
      instructions: instructions,
      tips: tips,
      history: history,
      culture: culture,
      nutrition: nutrition,
      imageUrl: imageUrl,
      gallery: gallery,
      videoUrl: videoUrl,
      isFavorite: isFavorite,
      rating: rating,
    );
  }

  // Helpers
  static List<String> _splitString(String? text) {
    if (text == null || text.trim().isEmpty) return [];
    // Split by semicolons, double-newlines, or newlines
    if (text.contains(';')) {
      return text.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    if (text.contains('\n')) {
      return text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    if (text.contains('|')) {
      return text.split('|').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [text.trim()];
  }

  static Map<String, String> _parseNutritionString(String? text) {
    final Map<String, String> result = {};
    if (text == null || text.trim().isEmpty) return result;

    // e.g. "Calories: 350; Fat: 15g; Carbs: 45g; Protein: 12g"
    final List<String> segments = _splitString(text);
    for (var segment in segments) {
      final parts = segment.split(':');
      if (parts.length >= 2) {
        final key = parts[0].trim();
        final val = parts.sublist(1).join(':').trim();
        result[key] = val;
      }
    }
    return result;
  }

  static List<String> _buildGalleryList(Map<String, dynamic> json) {
    final List<String> list = [];
    if (json['gallery'] is List) {
      return List<String>.from(json['gallery']);
    }
    if (json['gallery_1'] != null && json['gallery_1'].toString().isNotEmpty) {
      list.add(json['gallery_1'].toString());
    }
    if (json['gallery_2'] != null && json['gallery_2'].toString().isNotEmpty) {
      list.add(json['gallery_2'].toString());
    }
    if (json['gallery_3'] != null && json['gallery_3'].toString().isNotEmpty) {
      list.add(json['gallery_3'].toString());
    }
    return list;
  }
}
