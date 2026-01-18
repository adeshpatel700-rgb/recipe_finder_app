import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class SearchRecipes implements UseCase<List<Recipe>, SearchRecipesParams> {
  final RecipeRepository repository;

  SearchRecipes(this.repository);

  @override
  Future<Either<Failure, List<Recipe>>> call(SearchRecipesParams params) async {
    return await repository.searchRecipes(params.query);
  }
}

class SearchRecipesParams extends Equatable {
  final String query;

  const SearchRecipesParams({required this.query});

  @override
  List<Object> get props => [query];
}
