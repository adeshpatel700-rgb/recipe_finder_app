import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/recipe.dart';

abstract class RecipeRepository {
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query);
  Future<Either<Failure, List<Recipe>>> filterByArea(String area);
  Future<Either<Failure, List<Recipe>>> filterByCategory(String category);
  Future<Either<Failure, Recipe>> getRecipeDetails(String id);
  Future<Either<Failure, List<String>>> getCategories();
  Future<Either<Failure, List<String>>> getAreas();
}
