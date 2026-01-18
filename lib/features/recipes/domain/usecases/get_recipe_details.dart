import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class GetRecipeDetails implements UseCase<Recipe, GetRecipeDetailsParams> {
  final RecipeRepository repository;

  GetRecipeDetails(this.repository);

  @override
  Future<Either<Failure, Recipe>> call(GetRecipeDetailsParams params) async {
    return await repository.getRecipeDetails(params.id);
  }
}

class GetRecipeDetailsParams extends Equatable {
  final String id;

  const GetRecipeDetailsParams({required this.id});

  @override
  List<Object> get props => [id];
}
