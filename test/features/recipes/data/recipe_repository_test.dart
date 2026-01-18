import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_finder_app/core/error/exceptions.dart';
import 'package:recipe_finder_app/core/error/failures.dart';
import 'package:recipe_finder_app/core/network/network_info.dart';
import 'package:recipe_finder_app/features/recipes/data/datasources/recipe_local_data_source.dart';
import 'package:recipe_finder_app/features/recipes/data/datasources/recipe_remote_data_source.dart';
import 'package:recipe_finder_app/features/recipes/data/models/recipe_model.dart';
import 'package:recipe_finder_app/features/recipes/data/repositories/recipe_repository_impl.dart';

// Mock classes
class MockRemoteDataSource extends Mock implements RecipeRemoteDataSource {}
class MockLocalDataSource extends Mock implements RecipeLocalDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late RecipeRepositoryImpl repository;
  late MockRemoteDataSource mockRemoteDataSource;
  late MockLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockRemoteDataSource();
    mockLocalDataSource = MockLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = RecipeRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  const tRecipeModel = RecipeModel(
    idField: '1',
    nameField: 'Test Recipe',
    categoryField: 'Chicken',
    areaField: 'American',
    instructionsField: 'Test instructions',
    thumbnailField: 'https://example.com/image.jpg',
    youtubeUrlField: null,
    ingredientsField: ['Chicken'],
    measuresField: ['500g'],
  );

  const tRecipeModels = [tRecipeModel];

  group('searchRecipes', () {
    const tQuery = 'chicken';

    test('should check if device is online', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.searchRecipes(any()))
          .thenAnswer((_) async => tRecipeModels);
      when(() => mockLocalDataSource.cacheRecipe(any()))
          .thenAnswer((_) async => Future.value());

      // Act
      await repository.searchRecipes(tQuery);

      // Assert
      verify(() => mockNetworkInfo.isConnected);
    });

    group('device is online', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      });

      test('should return remote data when call to remote data source is successful',
          () async {
        // Arrange
        when(() => mockRemoteDataSource.searchRecipes(any()))
            .thenAnswer((_) async => tRecipeModels);
        when(() => mockLocalDataSource.cacheRecipe(any()))
            .thenAnswer((_) async => Future.value());

        // Act
        final result = await repository.searchRecipes(tQuery);

        // Assert
        verify(() => mockRemoteDataSource.searchRecipes(tQuery));
        expect(result.isRight(), true);
        result.fold(
          (failure) => fail('Should return Right'),
          (recipes) {
            expect(recipes.length, tRecipeModels.length);
            expect(recipes[0].id, tRecipeModel.id);
          },
        );
      });

      test('should cache data locally when call to remote data source is successful',
          () async {
        // Arrange
        when(() => mockRemoteDataSource.searchRecipes(any()))
            .thenAnswer((_) async => tRecipeModels);
        when(() => mockLocalDataSource.cacheRecipe(any()))
            .thenAnswer((_) async => Future.value());

        // Act
        await repository.searchRecipes(tQuery);

        // Assert
        verify(() => mockRemoteDataSource.searchRecipes(tQuery));
        verify(() => mockLocalDataSource.cacheRecipe(tRecipeModel));
      });

      test('should return ServerFailure when call to remote data source fails',
          () async {
        // Arrange
        when(() => mockRemoteDataSource.searchRecipes(any()))
            .thenThrow(ServerException('Server error'));

        // Act
        final result = await repository.searchRecipes(tQuery);

        // Assert
        verify(() => mockRemoteDataSource.searchRecipes(tQuery));
        expect(result, equals(const Left(ServerFailure('Server error'))));
      });
    });

    group('device is offline', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      });

      test('should return NetworkFailure when device is offline', () async {
        // Act
        final result = await repository.searchRecipes(tQuery);

        // Assert
        verifyZeroInteractions(mockRemoteDataSource);
        expect(result, equals(const Left(NetworkFailure('No internet connection'))));
      });
    });
  });

  group('getRecipeDetails', () {
    const tRecipeId = '1';

    group('device is online', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      });

      test('should return remote data when call is successful', () async {
        // Arrange
        when(() => mockRemoteDataSource.getRecipeDetails(any()))
            .thenAnswer((_) async => tRecipeModel);
        when(() => mockLocalDataSource.cacheRecipe(any()))
            .thenAnswer((_) async => Future.value());

        // Act
        final result = await repository.getRecipeDetails(tRecipeId);

        // Assert
        verify(() => mockRemoteDataSource.getRecipeDetails(tRecipeId));
        expect(result.isRight(), true);
      });

      test('should return cached data when remote call fails', () async {
        // Arrange
        when(() => mockRemoteDataSource.getRecipeDetails(any()))
            .thenThrow(ServerException('Server error'));
        when(() => mockLocalDataSource.getCachedRecipe(any()))
            .thenAnswer((_) async => tRecipeModel);

        // Act
        final result = await repository.getRecipeDetails(tRecipeId);

        // Assert
        verify(() => mockLocalDataSource.getCachedRecipe(tRecipeId));
        expect(result.isRight(), true);
      });
    });

    group('device is offline', () {
      setUp(() {
        when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      });

      test('should return cached data when available', () async {
        // Arrange
        when(() => mockLocalDataSource.getCachedRecipe(any()))
            .thenAnswer((_) async => tRecipeModel);

        // Act
        final result = await repository.getRecipeDetails(tRecipeId);

        // Assert
        verifyZeroInteractions(mockRemoteDataSource);
        verify(() => mockLocalDataSource.getCachedRecipe(tRecipeId));
        expect(result.isRight(), true);
      });

      test('should return NetworkFailure when no cached data', () async {
        // Arrange
        when(() => mockLocalDataSource.getCachedRecipe(any()))
            .thenAnswer((_) async => null);

        // Act
        final result = await repository.getRecipeDetails(tRecipeId);

        // Assert
        expect(result, equals(const Left(NetworkFailure('No internet connection'))));
      });
    });
  });

  group('getCategories', () {
    const tCategories = ['Chicken', 'Beef', 'Vegetarian'];

    test('should return categories when device is online', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemoteDataSource.getCategories())
          .thenAnswer((_) async => tCategories);

      // Act
      final result = await repository.getCategories();

      // Assert
      verify(() => mockRemoteDataSource.getCategories());
      expect(result, equals(const Right(tCategories)));
    });

    test('should return NetworkFailure when device is offline', () async {
      // Arrange
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      // Act
      final result = await repository.getCategories();

      // Assert
      verifyZeroInteractions(mockRemoteDataSource);
      expect(result, equals(const Left(NetworkFailure('No internet connection'))));
    });
  });
}
