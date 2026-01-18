import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../models/recipe_model.dart';

abstract class RecipeLocalDataSource {
  Future<void> cacheRecipe(RecipeModel recipe);
  Future<RecipeModel?> getCachedRecipe(String id);
  Future<List<RecipeModel>> getAllCachedRecipes();
  Future<void> clearCache();
}

class RecipeLocalDataSourceImpl implements RecipeLocalDataSource {
  final Box<RecipeModel> recipeBox;

  RecipeLocalDataSourceImpl(this.recipeBox);

  @override
  Future<void> cacheRecipe(RecipeModel recipe) async {
    try {
      await recipeBox.put(recipe.id, recipe);
    } catch (e) {
      throw CacheException('Failed to cache recipe');
    }
  }

  @override
  Future<RecipeModel?> getCachedRecipe(String id) async {
    try {
      return recipeBox.get(id);
    } catch (e) {
      throw CacheException('Failed to get cached recipe');
    }
  }

  @override
  Future<List<RecipeModel>> getAllCachedRecipes() async {
    try {
      return recipeBox.values.toList();
    } catch (e) {
      throw CacheException('Failed to get cached recipes');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await recipeBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear cache');
    }
  }
}
