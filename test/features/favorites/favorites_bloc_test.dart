import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_finder_app/core/error/failures.dart';
import 'package:recipe_finder_app/core/usecases/usecase.dart';
import 'package:recipe_finder_app/features/favorites/domain/usecases/add_favorite.dart';
import 'package:recipe_finder_app/features/favorites/domain/usecases/check_is_favorite.dart';
import 'package:recipe_finder_app/features/favorites/domain/usecases/get_favorites.dart';
import 'package:recipe_finder_app/features/favorites/domain/usecases/remove_favorite.dart';
import 'package:recipe_finder_app/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:recipe_finder_app/features/recipes/domain/entities/recipe.dart';

// Mock classes
class MockAddFavorite extends Mock implements AddFavorite {}
class MockRemoveFavorite extends Mock implements RemoveFavorite {}
class MockGetFavorites extends Mock implements GetFavorites {}
class MockCheckIsFavorite extends Mock implements CheckIsFavorite {}

void main() {
  late FavoritesBloc bloc;
  late MockAddFavorite mockAddFavorite;
  late MockRemoveFavorite mockRemoveFavorite;
  late MockGetFavorites mockGetFavorites;
  late MockCheckIsFavorite mockCheckIsFavorite;

  setUp(() {
    mockAddFavorite = MockAddFavorite();
    mockRemoveFavorite = MockRemoveFavorite();
    mockGetFavorites = MockGetFavorites();
    mockCheckIsFavorite = MockCheckIsFavorite();

    bloc = FavoritesBloc(
      addFavorite: mockAddFavorite,
      removeFavorite: mockRemoveFavorite,
      getFavorites: mockGetFavorites,
      checkIsFavorite: mockCheckIsFavorite,
    );

    // Register fallback values
    registerFallbackValue(const AddFavoriteParams(recipe: Recipe(
      id: '1',
      name: 'Test',
      thumbnail: 'url',
      ingredients: [],
      measures: [],
    )));
    registerFallbackValue(const RemoveFavoriteParams(recipeId: '1'));
    registerFallbackValue(NoParams());
    registerFallbackValue(const CheckIsFavoriteParams(recipeId: '1'));
  });

  tearDown(() {
    bloc.close();
  });

  const tRecipe = Recipe(
    id: '1',
    name: 'Test Recipe',
    thumbnail: 'https://example.com/image.jpg',
    ingredients: ['Ingredient 1'],
    measures: ['1 cup'],
  );

  const tRecipes = [tRecipe];

  group('FavoritesBloc', () {
    test('initial state should be FavoritesInitial', () {
      expect(bloc.state, equals(FavoritesInitial()));
    });

    group('LoadFavoritesEvent', () {
      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoritesLoading, FavoritesLoaded] when loading is successful',
        build: () {
          when(() => mockGetFavorites(any()))
              .thenAnswer((_) async => const Right(tRecipes));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadFavoritesEvent()),
        expect: () => [
          FavoritesLoading(),
          const FavoritesLoaded(tRecipes),
        ],
        verify: (_) {
          verify(() => mockGetFavorites(NoParams())).called(1);
        },
      );

      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoritesLoading, FavoritesError] when loading fails',
        build: () {
          when(() => mockGetFavorites(any()))
              .thenAnswer((_) async => const Left(CacheFailure('Cache error')));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadFavoritesEvent()),
        expect: () => [
          FavoritesLoading(),
          const FavoritesError('Cache error'),
        ],
      );
    });

    group('AddFavoriteEvent', () {
      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoriteStatusChanged] when adding is successful',
        build: () {
          when(() => mockAddFavorite(any()))
              .thenAnswer((_) async => const Right(null));
          when(() => mockGetFavorites(any()))
              .thenAnswer((_) async => const Right(tRecipes));
          return bloc;
        },
        act: (bloc) => bloc.add(const AddFavoriteEvent(tRecipe)),
        expect: () => [
          const FavoriteStatusChanged(true),
          FavoritesLoading(),
          const FavoritesLoaded(tRecipes),
        ],
        verify: (_) {
          verify(() => mockAddFavorite(const AddFavoriteParams(recipe: tRecipe)))
              .called(1);
        },
      );

      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoritesError] when adding fails',
        build: () {
          when(() => mockAddFavorite(any()))
              .thenAnswer((_) async => const Left(CacheFailure('Failed to add')));
          return bloc;
        },
        act: (bloc) => bloc.add(const AddFavoriteEvent(tRecipe)),
        expect: () => [
          const FavoritesError('Failed to add'),
        ],
      );
    });

    group('RemoveFavoriteEvent', () {
      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoriteStatusChanged] when removing is successful',
        build: () {
          when(() => mockRemoveFavorite(any()))
              .thenAnswer((_) async => const Right(null));
          when(() => mockGetFavorites(any()))
              .thenAnswer((_) async => const Right([]));
          return bloc;
        },
        act: (bloc) => bloc.add(const RemoveFavoriteEvent('1')),
        expect: () => [
          const FavoriteStatusChanged(false),
          FavoritesLoading(),
          const FavoritesLoaded([]),
        ],
        verify: (_) {
          verify(() => mockRemoveFavorite(const RemoveFavoriteParams(recipeId: '1')))
              .called(1);
        },
      );
    });

    group('CheckFavoriteStatusEvent', () {
      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoriteStatusLoaded] with true when recipe is favorite',
        build: () {
          when(() => mockCheckIsFavorite(any()))
              .thenAnswer((_) async => const Right(true));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckFavoriteStatusEvent('1')),
        expect: () => [
          const FavoriteStatusLoaded(true),
        ],
        verify: (_) {
          verify(() => mockCheckIsFavorite(const CheckIsFavoriteParams(recipeId: '1')))
              .called(1);
        },
      );

      blocTest<FavoritesBloc, FavoritesState>(
        'should emit [FavoriteStatusLoaded] with false when recipe is not favorite',
        build: () {
          when(() => mockCheckIsFavorite(any()))
              .thenAnswer((_) async => const Right(false));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckFavoriteStatusEvent('1')),
        expect: () => [
          const FavoriteStatusLoaded(false),
        ],
      );
    });
  });
}
