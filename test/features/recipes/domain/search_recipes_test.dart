import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_finder_app/core/error/failures.dart';
import 'package:recipe_finder_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_finder_app/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/search_recipes.dart';

class MockRecipeRepository extends Mock implements RecipeRepository {}

void main() {
  late SearchRecipes usecase;
  late MockRecipeRepository mockRepository;

  setUp(() {
    mockRepository = MockRecipeRepository();
    usecase = SearchRecipes(mockRepository);
  });

  const tQuery = 'chicken';
  const tRecipe = Recipe(
    id: '1',
    name: 'Chicken Recipe',
    thumbnail: 'https://example.com/image.jpg',
    ingredients: ['Chicken'],
    measures: ['500g'],
  );
  const tRecipes = [tRecipe];

  test('should get recipes from repository', () async {
    // Arrange
    when(() => mockRepository.searchRecipes(any()))
        .thenAnswer((_) async => const Right(tRecipes));

    // Act
    final result = await usecase(const SearchRecipesParams(query: tQuery));

    // Assert
    expect(result, const Right(tRecipes));
    verify(() => mockRepository.searchRecipes(tQuery));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return ServerFailure when repository call fails', () async {
    // Arrange
    when(() => mockRepository.searchRecipes(any()))
        .thenAnswer((_) async => const Left(ServerFailure('Server error')));

    // Act
    final result = await usecase(const SearchRecipesParams(query: tQuery));

    // Assert
    expect(result, const Left(ServerFailure('Server error')));
    verify(() => mockRepository.searchRecipes(tQuery));
  });
}
