import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_finder_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_finder_app/features/recipes/presentation/bloc/recipe_list/recipe_list_bloc.dart';
import 'package:recipe_finder_app/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:recipe_finder_app/features/favorites/presentation/bloc/favorites_bloc.dart';

class MockRecipeListBloc extends Mock implements RecipeListBloc {}
class MockFavoritesBloc extends Mock implements FavoritesBloc {}

void main() {
  late MockRecipeListBloc mockRecipeListBloc;
  late MockFavoritesBloc mockFavoritesBloc;

  setUp(() {
    mockRecipeListBloc = MockRecipeListBloc();
    mockFavoritesBloc = MockFavoritesBloc();

    // Register fallback values
    registerFallbackValue(RecipeListInitial());
    registerFallbackValue(FavoritesInitial());
  });

  const tRecipe = Recipe(
    id: '1',
    name: 'Test Recipe',
    category: 'Chicken',
    area: 'American',
    thumbnail: 'https://example.com/image.jpg',
    ingredients: ['Chicken'],
    measures: ['500g'],
  );

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<RecipeListBloc>.value(value: mockRecipeListBloc),
          BlocProvider<FavoritesBloc>.value(value: mockFavoritesBloc),
        ],
        child: Scaffold(
          body: RecipeCard(
            recipe: tRecipe,
            onTap: () {},
            onFavoriteToggle: () {},
            isFavorite: false,
          ),
        ),
      ),
    );
  }

  group('RecipeCard Widget', () {
    testWidgets('should display recipe name', (WidgetTester tester) async {
      // Arrange
      when(() => mockFavoritesBloc.state).thenReturn(FavoritesInitial());
      when(() => mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(FavoritesInitial()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Test Recipe'), findsOneWidget);
    });

    testWidgets('should display recipe category', (WidgetTester tester) async {
      // Arrange
      when(() => mockFavoritesBloc.state).thenReturn(FavoritesInitial());
      when(() => mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(FavoritesInitial()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Chicken'), findsOneWidget);
    });

    testWidgets('should display recipe area', (WidgetTester tester) async {
      // Arrange
      when(() => mockFavoritesBloc.state).thenReturn(FavoritesInitial());
      when(() => mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(FavoritesInitial()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('American'), findsWidgets);
    });

    testWidgets('should display favorite icon', (WidgetTester tester) async {
      // Arrange
      when(() => mockFavoritesBloc.state).thenReturn(FavoritesInitial());
      when(() => mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(FavoritesInitial()));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('should call onTap when card is tapped', (WidgetTester tester) async {
      // Arrange
      when(() => mockFavoritesBloc.state).thenReturn(FavoritesInitial());
      when(() => mockFavoritesBloc.stream).thenAnswer((_) => Stream.value(FavoritesInitial()));
      
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<RecipeListBloc>.value(value: mockRecipeListBloc),
              BlocProvider<FavoritesBloc>.value(value: mockFavoritesBloc),
            ],
            child: Scaffold(
              body: RecipeCard(
                recipe: tRecipe,
                onTap: () => wasTapped = true,
                onFavoriteToggle: () {},
                isFavorite: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(RecipeCard));
      await tester.pumpAndSettle();

      // Assert
      expect(wasTapped, true);
    });
  });
}
