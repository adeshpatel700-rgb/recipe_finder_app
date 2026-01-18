import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class FilterByCategory implements UseCase<List<Recipe>, FilterByCategoryParams> {
  final RecipeRepository repository;

  FilterByCategory(this.repository);

  @override
  Future<Either<Failure, List<Recipe>>> call(FilterByCategoryParams params) async {
    return await repository.filterByCategory(params.category);
  }
}

class FilterByCategoryParams extends Equatable {
  final String category;

  const FilterByCategoryParams({required this.category});

  @override
  List<Object> get props => [category];
}
