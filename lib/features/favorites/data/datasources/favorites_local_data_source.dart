import 'package:hive/hive.dart';
import '../../../../core/error/exceptions.dart';
import '../../../recipes/data/models/recipe_model.dart';

abstract class FavoritesLocalDataSource {
  Future<void> addFavorite(RecipeModel recipe);
  Future<void> removeFavorite(String recipeId);
  Future<List<RecipeModel>> getFavorites();
  Future<bool> isFavorite(String recipeId);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  final Box<RecipeModel> favoritesBox;

  FavoritesLocalDataSourceImpl(this.favoritesBox);

  @override
  Future<void> addFavorite(RecipeModel recipe) async {
    try {
      await favoritesBox.put(recipe.id, recipe);
    } catch (e) {
      throw CacheException('Failed to add favorite');
    }
  }

  @override
  Future<void> removeFavorite(String recipeId) async {
    try {
      await favoritesBox.delete(recipeId);
    } catch (e) {
      throw CacheException('Failed to remove favorite');
    }
  }

  @override
  Future<List<RecipeModel>> getFavorites() async {
    try {
      return favoritesBox.values.toList();
    } catch (e) {
      throw CacheException('Failed to get favorites');
    }
  }

  @override
  Future<bool> isFavorite(String recipeId) async {
    try {
      return favoritesBox.containsKey(recipeId);
    } catch (e) {
      throw CacheException('Failed to check favorite status');
    }
  }
}
