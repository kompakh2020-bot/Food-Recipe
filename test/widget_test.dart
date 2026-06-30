import 'package:flutter_test/flutter_test.dart';
import 'package:untitled/data/models/recipe_model.dart';
import 'package:untitled/utils/recipe_seeder.dart';

void main() {
  group('RecipeModel Parsing Tests', () {
    test('Should parse a RecipeModel from valid JSON', () {
      final json = {
        'id': 'test-1',
        'title': 'Test Nasi Lemak',
        'subtitle': 'A delicious test dish',
        'description': 'Description here',
        'category': 'Rice',
        'state': 'Selangor',
        'difficulty': 'Easy',
        'prep_time': '10 mins',
        'cook_time': '20 mins',
        'servings': '2 servings',
        'ingredients': ['Rice', 'Coconut Milk'],
        'instructions': ['Wash rice', 'Cook rice'],
        'tips': 'Cook on low heat',
        'history': 'Created for tests',
        'culture': 'Traditional coding culture',
        'nutrition': {'Calories': '150 kcal'},
        'image_url': 'https://example.com/image.jpg',
        'gallery_1': 'https://example.com/gallery1.jpg',
        'gallery_2': 'https://example.com/gallery2.jpg',
        'gallery_3': '',
        'video_url': 'https://example.com/video',
        'favorite': true,
        'rating': 4.8
      };

      final recipe = RecipeModel.fromJson(json);

      expect(recipe.id, 'test-1');
      expect(recipe.title, 'Test Nasi Lemak');
      expect(recipe.isFavorite, true);
      expect(recipe.rating, 4.8);
      expect(recipe.ingredients.length, 2);
      expect(recipe.gallery.length, 2);
    });

    test('Should parse from Google Sheets raw rows correctly', () {
      final headers = [
        'id', 'title', 'subtitle', 'description', 'category', 'state',
        'difficulty', 'prep_time', 'cook_time', 'servings', 'ingredients',
        'instructions', 'tips', 'history', 'culture', 'nutrition',
        'image_url', 'gallery_1', 'gallery_2', 'gallery_3', 'video_url',
        'favorite', 'rating'
      ];
      final row = [
        '1', 'Nasi Lemak', 'National breakfast', 'Fragrant rice...', 'Rice', 'Selangor',
        'Medium', '10m', '30m', '4 pax', 'Rice; Coconut; Anchovy',
        '1. Boil; 2. Sauté', 'Serve hot', 'Old history', 'Malay culture', 'Calories:500; Fat:12g',
        'http://image.png', 'http://gal1.png', '', '', '', 'TRUE', '4.9'
      ];

      final recipe = RecipeModel.fromSheetsRow(row, headers);

      expect(recipe.id, '1');
      expect(recipe.title, 'Nasi Lemak');
      expect(recipe.ingredients, ['Rice', 'Coconut', 'Anchovy']);
      expect(recipe.instructions, ['1. Boil', '2. Sauté']);
      expect(recipe.nutrition['Calories'], '500');
      expect(recipe.nutrition['Fat'], '12g');
      expect(recipe.isFavorite, true);
      expect(recipe.rating, 4.9);
    });
  });

  group('Seed Database Verification', () {
    test('Seed list must contain at least 100 recipes', () {
      final list = RecipeSeeder.getSeedRecipes();
      expect(list.length, greaterThanOrEqualTo(100));
    });
  });
}
