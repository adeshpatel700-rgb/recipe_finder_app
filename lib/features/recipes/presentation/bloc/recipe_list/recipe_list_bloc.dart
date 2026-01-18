import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/entities/recipe.dart';
import '../../../domain/usecases/filter_by_area.dart';
import '../../../domain/usecases/filter_by_category.dart';
import '../../../domain/usecases/get_areas.dart';
import '../../../domain/usecases/get_categories.dart';
import '../../../domain/usecases/search_recipes.dart';

part 'recipe_list_event.dart';
part 'recipe_list_state.dart';

class RecipeListBloc extends Bloc<RecipeListEvent, RecipeListState> {
  final SearchRecipes searchRecipes;
  final FilterByArea filterByArea;
  final FilterByCategory filterByCategory;
  final GetCategories getCategories;
  final GetAreas getAreas;

  Timer? _debounce;

  RecipeListBloc({
    required this.searchRecipes,
    required this.filterByArea,
    required this.filterByCategory,
    required this.getCategories,
    required this.getAreas,
  }) : super(RecipeListInitial()) {
    on<SearchRecipesEvent>(_onSearchRecipes);
    on<FilterByAreaEvent>(_onFilterByArea);
    on<FilterByCategoryEvent>(_onFilterByCategory);
    on<ClearFiltersEvent>(_onClearFilters);
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<LoadAreasEvent>(_onLoadAreas);
    on<ToggleViewModeEvent>(_onToggleViewMode);
  }

  Future<void> _onSearchRecipes(
    SearchRecipesEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Use a Completer to properly handle async debouncing
    final completer = Completer<void>();
    
    _debounce = Timer(const Duration(milliseconds: 500), () {
      completer.complete();
    });

    // Wait for debounce to complete
    await completer.future;

    // Check if the emitter is still active
    if (emit.isDone) return;

    if (event.query.isEmpty) {
      emit(const RecipeListLoaded(recipes: []));
      return;
    }

    emit(RecipeListLoading());

    final result = await searchRecipes(SearchRecipesParams(query: event.query));

    // Check again before emitting
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(RecipeListError(failure.message)),
      (recipes) => emit(RecipeListLoaded(
        recipes: recipes,
        searchQuery: event.query,
      )),
    );
  }

  Future<void> _onFilterByArea(
    FilterByAreaEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(RecipeListLoading());

    final result = await filterByArea(FilterByAreaParams(area: event.area));

    result.fold(
      (failure) => emit(RecipeListError(failure.message)),
      (recipes) {
        if (state is RecipeListLoaded) {
          final currentState = state as RecipeListLoaded;
          emit(currentState.copyWith(
            recipes: recipes,
            selectedArea: event.area,
          ));
        } else {
          emit(RecipeListLoaded(
            recipes: recipes,
            selectedArea: event.area,
          ));
        }
      },
    );
  }

  Future<void> _onFilterByCategory(
    FilterByCategoryEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(RecipeListLoading());

    final result = await filterByCategory(FilterByCategoryParams(category: event.category));

    result.fold(
      (failure) => emit(RecipeListError(failure.message)),
      (recipes) {
        if (state is RecipeListLoaded) {
          final currentState = state as RecipeListLoaded;
          emit(currentState.copyWith(
            recipes: recipes,
            selectedCategory: event.category,
          ));
        } else {
          emit(RecipeListLoaded(
            recipes: recipes,
            selectedCategory: event.category,
          ));
        }
      },
    );
  }

  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    emit(const RecipeListLoaded(recipes: []));
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    final result = await getCategories(NoParams());

    result.fold(
      (failure) => emit(RecipeListError(failure.message)),
      (categories) => emit(CategoriesLoaded(categories)),
    );
  }

  Future<void> _onLoadAreas(
    LoadAreasEvent event,
    Emitter<RecipeListState> emit,
  ) async {
    final result = await getAreas(NoParams());

    result.fold(
      (failure) => emit(RecipeListError(failure.message)),
      (areas) => emit(AreasLoaded(areas)),
    );
  }

  void _onToggleViewMode(
    ToggleViewModeEvent event,
    Emitter<RecipeListState> emit,
  ) {
    if (state is RecipeListLoaded) {
      final currentState = state as RecipeListLoaded;
      final newViewMode = currentState.viewMode == ViewMode.grid
          ? ViewMode.list
          : ViewMode.grid;
      emit(currentState.copyWith(viewMode: newViewMode));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
