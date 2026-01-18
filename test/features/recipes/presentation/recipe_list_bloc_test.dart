import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_finder_app/core/error/failures.dart';
import 'package:recipe_finder_app/core/usecases/usecase.dart';
import 'package:recipe_finder_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/filter_by_area.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/filter_by_category.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/get_areas.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/get_categories.dart';
import 'package:recipe_finder_app/features/recipes/domain/usecases/search_recipes.dart';
import 'package:recipe_finder_app/features/recipes/presentation/bloc/recipe_list/recipe_list_bloc.dart';

// Mock classes
class MockSearchRecipes extends Mock implements SearchRecipes {}
class MockFilterByArea extends Mock implements FilterByArea {}
class MockFilterByCategory extends Mock implements FilterByCategory {}
class MockGetCategories extends Mock implements GetCategories {}
class MockGetAreas extends Mock implements GetAreas {}

void main() {
  late RecipeListBloc bloc;
  late MockSearchRecipes mockSearchRecipes;
  late MockFilterByArea mockFilterByArea;
  late MockFilterByCategory mockFilterByCategory;
  late MockGetCategories mockGetCategories;
  late MockGetAreas mockGetAreas;

  setUp(() {
    mockSearchRecipes = MockSearchRecipes();
    mockFilterByArea = MockFilterByArea();
    mockFilterByCategory = MockFilterByCategory();
    mockGetCategories = MockGetCategories();
    mockGetAreas = MockGetAreas();

    bloc = RecipeListBloc(
      searchRecipes: mockSearchRecipes,
      filterByArea: mockFilterByArea,
      filterByCategory: mockFilterByCategory,
      getCategories: mockGetCategories,
      getAreas: mockGetAreas,
    );

    // Register fallback values
    registerFallbackValue(const SearchRecipesParams(query: ''));
    registerFallbackValue(const FilterByAreaParams(area: ''));
    registerFallbackValue(const FilterByCategoryParams(category: ''));
    registerFallbackValue(NoParams());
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
  const tCategories = ['Chicken', 'Beef', 'Vegetarian'];
  const tAreas = ['American', 'Italian', 'Japanese'];

  group('RecipeListBloc', () {
    test('initial state should be RecipeListInitial', () {
      expect(bloc.state, equals(RecipeListInitial()));
    });

    group('SearchRecipesEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoading, RecipeListLoaded] when search is successful',
        build: () {
          when(() => mockSearchRecipes(any()))
              .thenAnswer((_) async => const Right(tRecipes));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchRecipesEvent('chicken')),
        wait: const Duration(milliseconds: 600), // Wait for debounce
        expect: () => [
          RecipeListLoading(),
          const RecipeListLoaded(recipes: tRecipes, searchQuery: 'chicken'),
        ],
        verify: (_) {
          verify(() => mockSearchRecipes(const SearchRecipesParams(query: 'chicken')))
              .called(1);
        },
      );

      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoading, RecipeListError] when search fails',
        build: () {
          when(() => mockSearchRecipes(any()))
              .thenAnswer((_) async => const Left(ServerFailure('Server error')));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchRecipesEvent('chicken')),
        wait: const Duration(milliseconds: 600),
        expect: () => [
          RecipeListLoading(),
          const RecipeListError('Server error'),
        ],
      );

      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoaded] with empty list when search query is empty',
        build: () => bloc,
        act: (bloc) => bloc.add(const SearchRecipesEvent('')),
        wait: const Duration(milliseconds: 600),
        expect: () => [
          const RecipeListLoaded(recipes: []),
        ],
      );
    });

    group('FilterByAreaEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoading, RecipeListLoaded] when filter is successful',
        build: () {
          when(() => mockFilterByArea(any()))
              .thenAnswer((_) async => const Right(tRecipes));
          return bloc;
        },
        act: (bloc) => bloc.add(const FilterByAreaEvent('Italian')),
        expect: () => [
          RecipeListLoading(),
          const RecipeListLoaded(recipes: tRecipes, selectedArea: 'Italian'),
        ],
        verify: (_) {
          verify(() => mockFilterByArea(const FilterByAreaParams(area: 'Italian')))
              .called(1);
        },
      );
    });

    group('FilterByCategoryEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoading, RecipeListLoaded] when filter is successful',
        build: () {
          when(() => mockFilterByCategory(any()))
              .thenAnswer((_) async => const Right(tRecipes));
          return bloc;
        },
        act: (bloc) => bloc.add(const FilterByCategoryEvent('Chicken')),
        expect: () => [
          RecipeListLoading(),
          const RecipeListLoaded(recipes: tRecipes, selectedCategory: 'Chicken'),
        ],
        verify: (_) {
          verify(() => mockFilterByCategory(const FilterByCategoryParams(category: 'Chicken')))
              .called(1);
        },
      );
    });

    group('LoadCategoriesEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [CategoriesLoaded] when loading is successful',
        build: () {
          when(() => mockGetCategories(any()))
              .thenAnswer((_) async => const Right(tCategories));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadCategoriesEvent()),
        expect: () => [
          const CategoriesLoaded(tCategories),
        ],
        verify: (_) {
          verify(() => mockGetCategories(NoParams())).called(1);
        },
      );
    });

    group('LoadAreasEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [AreasLoaded] when loading is successful',
        build: () {
          when(() => mockGetAreas(any()))
              .thenAnswer((_) async => const Right(tAreas));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadAreasEvent()),
        expect: () => [
          const AreasLoaded(tAreas),
        ],
        verify: (_) {
          verify(() => mockGetAreas(NoParams())).called(1);
        },
      );
    });

    group('ClearFiltersEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should emit [RecipeListLoaded] with empty recipes',
        build: () => bloc,
        act: (bloc) => bloc.add(ClearFiltersEvent()),
        expect: () => [
          const RecipeListLoaded(recipes: []),
        ],
      );
    });

    group('ToggleViewModeEvent', () {
      blocTest<RecipeListBloc, RecipeListState>(
        'should toggle view mode from grid to list',
        build: () => bloc,
        seed: () => const RecipeListLoaded(recipes: tRecipes, viewMode: ViewMode.grid),
        act: (bloc) => bloc.add(ToggleViewModeEvent()),
        expect: () => [
          const RecipeListLoaded(recipes: tRecipes, viewMode: ViewMode.list),
        ],
      );

      blocTest<RecipeListBloc, RecipeListState>(
        'should toggle view mode from list to grid',
        build: () => bloc,
        seed: () => const RecipeListLoaded(recipes: tRecipes, viewMode: ViewMode.list),
        act: (bloc) => bloc.add(ToggleViewModeEvent()),
        expect: () => [
          const RecipeListLoaded(recipes: tRecipes, viewMode: ViewMode.grid),
        ],
      );
    });
  });
}
