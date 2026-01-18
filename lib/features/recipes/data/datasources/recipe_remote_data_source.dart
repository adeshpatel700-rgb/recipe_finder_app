import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/recipe_model.dart';

abstract class RecipeRemoteDataSource {
  Future<List<RecipeModel>> searchRecipes(String query);
  Future<List<RecipeModel>> filterByArea(String area);
  Future<List<RecipeModel>> filterByCategory(String category);
  Future<RecipeModel> getRecipeDetails(String id);
  Future<List<String>> getCategories();
  Future<List<String>> getAreas();
}

class RecipeRemoteDataSourceImpl implements RecipeRemoteDataSource {
  final Dio dio;

  RecipeRemoteDataSourceImpl(this.dio);

  @override
  Future<List<RecipeModel>> searchRecipes(String query) async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/search.php',
        queryParameters: {'s': query},
      );

      if (response.statusCode == 200) {
        final meals = response.data['meals'] as List?;
        if (meals == null || meals.isEmpty) {
          return [];
        }
        return meals.map((meal) => RecipeModel.fromJson(meal)).toList();
      } else {
        throw ServerException('Failed to search recipes');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    }
  }

  @override
  Future<List<RecipeModel>> filterByArea(String area) async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/filter.php',
        queryParameters: {'a': area},
      );

      if (response.statusCode == 200) {
        final meals = response.data['meals'] as List?;
        if (meals == null || meals.isEmpty) {
          return [];
        }

        // Filter endpoint returns limited data, fetch full details in parallel for performance
        final futures =
            meals.map((meal) => getRecipeDetails(meal['idMeal'])).toList();
        final results = await Future.wait(
          futures,
          eagerError: false,
        );

        return results;
      } else {
        throw ServerException('Failed to filter recipes by area');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException('Failed to filter recipes by area');
    }
  }

  @override
  Future<List<RecipeModel>> filterByCategory(String category) async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/filter.php',
        queryParameters: {'c': category},
      );

      if (response.statusCode == 200) {
        final meals = response.data['meals'] as List?;
        if (meals == null || meals.isEmpty) {
          return [];
        }

        // Filter endpoint returns limited data, fetch full details in parallel for performance
        final futures =
            meals.map((meal) => getRecipeDetails(meal['idMeal'])).toList();
        final results = await Future.wait(
          futures,
          eagerError: false,
        );

        return results;
      } else {
        throw ServerException('Failed to filter recipes by category');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    } catch (e) {
      throw ServerException('Failed to filter recipes by category');
    }
  }

  @override
  Future<RecipeModel> getRecipeDetails(String id) async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/lookup.php',
        queryParameters: {'i': id},
      );

      if (response.statusCode == 200) {
        final meals = response.data['meals'] as List?;
        if (meals == null || meals.isEmpty) {
          throw ServerException('Recipe not found');
        }
        return RecipeModel.fromJson(meals[0]);
      } else {
        throw ServerException('Failed to get recipe details');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await dio.get('${AppConstants.baseUrl}/categories.php');

      if (response.statusCode == 200) {
        final categories = response.data['categories'] as List?;
        if (categories == null || categories.isEmpty) {
          return [];
        }
        return categories.map((cat) => cat['strCategory'] as String).toList();
      } else {
        throw ServerException('Failed to get categories');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    }
  }

  @override
  Future<List<String>> getAreas() async {
    try {
      final response = await dio.get(
        '${AppConstants.baseUrl}/list.php',
        queryParameters: {'a': 'list'},
      );

      if (response.statusCode == 200) {
        final areas = response.data['meals'] as List?;
        if (areas == null || areas.isEmpty) {
          return [];
        }
        return areas.map((area) => area['strArea'] as String).toList();
      } else {
        throw ServerException('Failed to get areas');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Network error occurred');
    }
  }
}
