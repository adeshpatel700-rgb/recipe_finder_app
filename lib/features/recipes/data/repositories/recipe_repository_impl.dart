import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_local_data_source.dart';
import '../datasources/recipe_remote_data_source.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource remoteDataSource;
  final RecipeLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  RecipeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remoteDataSource.searchRecipes(query);
        // Cache the recipes
        for (var recipe in recipes) {
          await localDataSource.cacheRecipe(recipe);
        }
        return Right(recipes.map((model) => model.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> filterByArea(String area) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remoteDataSource.filterByArea(area);
        // Cache the recipes
        for (var recipe in recipes) {
          await localDataSource.cacheRecipe(recipe);
        }
        return Right(recipes.map((model) => model.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> filterByCategory(String category) async {
    if (await networkInfo.isConnected) {
      try {
        final recipes = await remoteDataSource.filterByCategory(category);
        // Cache the recipes
        for (var recipe in recipes) {
          await localDataSource.cacheRecipe(recipe);
        }
        return Right(recipes.map((model) => model.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Recipe>> getRecipeDetails(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final recipe = await remoteDataSource.getRecipeDetails(id);
        // Cache the recipe
        await localDataSource.cacheRecipe(recipe);
        return Right(recipe.toEntity());
      } on ServerException catch (e) {
        // Try to get from cache
        try {
          final cachedRecipe = await localDataSource.getCachedRecipe(id);
          if (cachedRecipe != null) {
            return Right(cachedRecipe.toEntity());
          }
          return Left(ServerFailure(e.message));
        } on CacheException {
          return Left(ServerFailure(e.message));
        }
      }
    } else {
      // Try to get from cache
      try {
        final cachedRecipe = await localDataSource.getCachedRecipe(id);
        if (cachedRecipe != null) {
          return Right(cachedRecipe.toEntity());
        }
        return const Left(NetworkFailure('No internet connection'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getCategories();
        return Right(categories);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getAreas() async {
    if (await networkInfo.isConnected) {
      try {
        final areas = await remoteDataSource.getAreas();
        return Right(areas);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}
