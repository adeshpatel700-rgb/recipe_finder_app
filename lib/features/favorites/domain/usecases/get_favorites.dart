import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../repositories/favorites_repository.dart';

class GetFavorites implements UseCase<List<Recipe>, NoParams> {
  final FavoritesRepository repository;

  GetFavorites(this.repository);

  @override
  Future<Either<Failure, List<Recipe>>> call(NoParams params) async {
    return await repository.getFavorites();
  }
}
