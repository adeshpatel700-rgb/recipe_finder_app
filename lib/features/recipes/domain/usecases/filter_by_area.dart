import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class FilterByArea implements UseCase<List<Recipe>, FilterByAreaParams> {
  final RecipeRepository repository;

  FilterByArea(this.repository);

  @override
  Future<Either<Failure, List<Recipe>>> call(FilterByAreaParams params) async {
    return await repository.filterByArea(params.area);
  }
}

class FilterByAreaParams extends Equatable {
  final String area;

  const FilterByAreaParams({required this.area});

  @override
  List<Object> get props => [area];
}
