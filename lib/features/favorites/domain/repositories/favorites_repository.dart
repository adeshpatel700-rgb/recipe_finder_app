import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../recipes/domain/entities/recipe.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, void>> addFavorite(Recipe recipe);
  Future<Either<Failure, void>> removeFavorite(String recipeId);
  Future<Either<Failure, List<Recipe>>> getFavorites();
  Future<Either<Failure, bool>> isFavorite(String recipeId);
}
