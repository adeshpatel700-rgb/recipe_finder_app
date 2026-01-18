import 'package:hive/hive.dart';
import '../../domain/entities/recipe.dart';

part 'recipe_model.g.dart';

@HiveType(typeId: 0)
class RecipeModel extends Recipe {
  @HiveField(0)
  final String idField;
  @HiveField(1)
  final String nameField;
  @HiveField(2)
  final String? categoryField;
  @HiveField(3)
  final String? areaField;
  @HiveField(4)
  final String? instructionsField;
  @HiveField(5)
  final String thumbnailField;
  @HiveField(6)
  final String? youtubeUrlField;
  @HiveField(7)
  final List<String> ingredientsField;
  @HiveField(8)
  final List<String> measuresField;

  const RecipeModel({
    required this.idField,
    required this.nameField,
    this.categoryField,
    this.areaField,
    this.instructionsField,
    required this.thumbnailField,
    this.youtubeUrlField,
    required this.ingredientsField,
    required this.measuresField,
  }) : super(
          id: idField,
          name: nameField,
          category: categoryField,
          area: areaField,
          instructions: instructionsField,
          thumbnail: thumbnailField,
          youtubeUrl: youtubeUrlField,
          ingredients: ingredientsField,
          measures: measuresField,
        );

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    // Extract ingredients and measures
    List<String> ingredients = [];
    List<String> measures = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null &&
          ingredient.toString().trim().isNotEmpty &&
          ingredient.toString().trim() != 'null') {
        ingredients.add(ingredient.toString().trim());
        measures.add(measure?.toString().trim() ?? '');
      }
    }

    return RecipeModel(
      idField: json['idMeal'] ?? '',
      nameField: json['strMeal'] ?? '',
      categoryField: json['strCategory'],
      areaField: json['strArea'],
      instructionsField: json['strInstructions'],
      thumbnailField: json['strMealThumb'] ?? '',
      youtubeUrlField: json['strYoutube'],
      ingredientsField: ingredients,
      measuresField: measures,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'idMeal': idField,
      'strMeal': nameField,
      'strCategory': categoryField,
      'strArea': areaField,
      'strInstructions': instructionsField,
      'strMealThumb': thumbnailField,
      'strYoutube': youtubeUrlField,
    };

    // Add ingredients and measures
    for (int i = 0; i < ingredientsField.length; i++) {
      data['strIngredient${i + 1}'] = ingredientsField[i];
      data['strMeasure${i + 1}'] = i < measuresField.length ? measuresField[i] : '';
    }

    return data;
  }

  Recipe toEntity() {
    return Recipe(
      id: idField,
      name: nameField,
      category: categoryField,
      area: areaField,
      instructions: instructionsField,
      thumbnail: thumbnailField,
      youtubeUrl: youtubeUrlField,
      ingredients: ingredientsField,
      measures: measuresField,
    );
  }

  factory RecipeModel.fromEntity(Recipe recipe) {
    return RecipeModel(
      idField: recipe.id,
      nameField: recipe.name,
      categoryField: recipe.category,
      areaField: recipe.area,
      instructionsField: recipe.instructions,
      thumbnailField: recipe.thumbnail,
      youtubeUrlField: recipe.youtubeUrl,
      ingredientsField: recipe.ingredients,
      measuresField: recipe.measures,
    );
  }
}
