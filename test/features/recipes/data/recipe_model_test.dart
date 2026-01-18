import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_finder_app/features/recipes/data/models/recipe_model.dart';

void main() {
  group('RecipeModel', () {
    test('should create RecipeModel from JSON', () {
      // Arrange
      final json = {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Mix ingredients and cook',
        'strMealThumb': 'https://example.com/image.jpg',
        'strYoutube': 'https://youtube.com/watch?v=test',
        'strIngredient1': 'Chicken',
        'strIngredient2': 'Soy Sauce',
        'strMeasure1': '500g',
        'strMeasure2': '2 tbsp',
      };

      // Act
      final model = RecipeModel.fromJson(json);

      // Assert
      expect(model.idField, '52772');
      expect(model.nameField, 'Teriyaki Chicken');
      expect(model.categoryField, 'Chicken');
      expect(model.areaField, 'Japanese');
      expect(model.ingredientsField.length, 2);
      expect(model.ingredientsField[0], 'Chicken');
      expect(model.measuresField[0], '500g');
    });

    test('should convert RecipeModel to JSON', () {
      // Arrange
      const model = RecipeModel(
        idField: '52772',
        nameField: 'Teriyaki Chicken',
        categoryField: 'Chicken',
        areaField: 'Japanese',
        instructionsField: 'Mix ingredients and cook',
        thumbnailField: 'https://example.com/image.jpg',
        youtubeUrlField: 'https://youtube.com/watch?v=test',
        ingredientsField: ['Chicken', 'Soy Sauce'],
        measuresField: ['500g', '2 tbsp'],
      );

      // Act
      final json = model.toJson();

      // Assert
      expect(json['idMeal'], '52772');
      expect(json['strMeal'], 'Teriyaki Chicken');
      expect(json['strCategory'], 'Chicken');
      expect(json['strIngredient1'], 'Chicken');
      expect(json['strMeasure1'], '500g');
    });

    test('should convert RecipeModel to Entity', () {
      // Arrange
      const model = RecipeModel(
        idField: '52772',
        nameField: 'Teriyaki Chicken',
        categoryField: 'Chicken',
        areaField: 'Japanese',
        instructionsField: 'Mix ingredients and cook',
        thumbnailField: 'https://example.com/image.jpg',
        youtubeUrlField: null,
        ingredientsField: ['Chicken'],
        measuresField: ['500g'],
      );

      // Act
      final entity = model.toEntity();

      // Assert
      expect(entity.id, '52772');
      expect(entity.name, 'Teriyaki Chicken');
      expect(entity.category, 'Chicken');
      expect(entity.ingredients.length, 1);
    });
  });
}
