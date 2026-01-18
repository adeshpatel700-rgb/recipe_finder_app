import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/favorites_repository.dart';

class CheckIsFavorite implements UseCase<bool, CheckIsFavoriteParams> {
  final FavoritesRepository repository;

  CheckIsFavorite(this.repository);

  @override
  Future<Either<Failure, bool>> call(CheckIsFavoriteParams params) async {
    return await repository.isFavorite(params.recipeId);
  }
}

class CheckIsFavoriteParams extends Equatable {
  final String recipeId;

  const CheckIsFavoriteParams({required this.recipeId});

  @override
  List<Object> get props => [recipeId];
}
