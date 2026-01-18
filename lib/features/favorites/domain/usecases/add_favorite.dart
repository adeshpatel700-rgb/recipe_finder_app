import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../repositories/favorites_repository.dart';

class AddFavorite implements UseCase<void, AddFavoriteParams> {
  final FavoritesRepository repository;

  AddFavorite(this.repository);

  @override
  Future<Either<Failure, void>> call(AddFavoriteParams params) async {
    return await repository.addFavorite(params.recipe);
  }
}

class AddFavoriteParams extends Equatable {
  final Recipe recipe;

  const AddFavoriteParams({required this.recipe});

  @override
  List<Object> get props => [recipe];
}
