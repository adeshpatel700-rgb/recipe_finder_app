import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/network/network_info.dart';
import 'features/favorites/data/datasources/favorites_local_data_source.dart';
import 'features/favorites/data/repositories/favorites_repository_impl.dart';
import 'features/favorites/domain/repositories/favorites_repository.dart';
import 'features/favorites/domain/usecases/add_favorite.dart';
import 'features/favorites/domain/usecases/check_is_favorite.dart';
import 'features/favorites/domain/usecases/get_favorites.dart';
import 'features/favorites/domain/usecases/remove_favorite.dart';
import 'features/favorites/presentation/bloc/favorites_bloc.dart';
import 'features/recipes/data/datasources/recipe_local_data_source.dart';
import 'features/recipes/data/datasources/recipe_remote_data_source.dart';
import 'features/recipes/data/models/recipe_model.dart';
import 'features/recipes/data/repositories/recipe_repository_impl.dart';
import 'features/recipes/domain/repositories/recipe_repository.dart';
import 'features/recipes/domain/usecases/filter_by_area.dart';
import 'features/recipes/domain/usecases/filter_by_category.dart';
import 'features/recipes/domain/usecases/get_areas.dart';
import 'features/recipes/domain/usecases/get_categories.dart';
import 'features/recipes/domain/usecases/get_recipe_details.dart';
import 'features/recipes/domain/usecases/search_recipes.dart';
import 'features/recipes/presentation/bloc/recipe_list/recipe_list_bloc.dart';
import 'features/recipes/presentation/bloc/recipe_detail/recipe_detail_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(RecipeModelAdapter());

  // Open boxes
  final recipeBox = await Hive.openBox<RecipeModel>(AppConstants.recipeCacheBoxName);
  final favoritesBox = await Hive.openBox<RecipeModel>(AppConstants.favoritesBoxName);

  //! Features - Recipes
  // Bloc
  sl.registerFactory(
    () => RecipeListBloc(
      searchRecipes: sl(),
      filterByArea: sl(),
      filterByCategory: sl(),
      getCategories: sl(),
      getAreas: sl(),
    ),
  );

  sl.registerFactory(
    () => RecipeDetailBloc(
      getRecipeDetails: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => SearchRecipes(sl()));
  sl.registerLazySingleton(() => FilterByArea(sl()));
  sl.registerLazySingleton(() => FilterByCategory(sl()));
  sl.registerLazySingleton(() => GetRecipeDetails(sl()));
  sl.registerLazySingleton(() => GetCategories(sl()));
  sl.registerLazySingleton(() => GetAreas(sl()));

  // Repository
  sl.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<RecipeRemoteDataSource>(
    () => RecipeRemoteDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<RecipeLocalDataSource>(
    () => RecipeLocalDataSourceImpl(recipeBox),
  );

  //! Features - Favorites
  // Bloc
  sl.registerFactory(
    () => FavoritesBloc(
      addFavorite: sl(),
      removeFavorite: sl(),
      getFavorites: sl(),
      checkIsFavorite: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => AddFavorite(sl()));
  sl.registerLazySingleton(() => RemoveFavorite(sl()));
  sl.registerLazySingleton(() => GetFavorites(sl()));
  sl.registerLazySingleton(() => CheckIsFavorite(sl()));

  // Repository
  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(
      localDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<FavoritesLocalDataSource>(
    () => FavoritesLocalDataSourceImpl(favoritesBox),
  );

  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  //! External
  sl.registerLazySingleton(() => Dio(
        BaseOptions(
          baseUrl: AppConstants.baseUrl,
          connectTimeout: const Duration(milliseconds: AppConstants.connectionTimeout),
          receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        ),
      ));
  sl.registerLazySingleton(() => Connectivity());
}
