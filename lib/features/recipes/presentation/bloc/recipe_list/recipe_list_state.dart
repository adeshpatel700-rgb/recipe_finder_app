part of 'recipe_list_bloc.dart';

enum ViewMode { grid, list }

abstract class RecipeListState extends Equatable {
  const RecipeListState();

  @override
  List<Object?> get props => [];
}

class RecipeListInitial extends RecipeListState {}

class RecipeListLoading extends RecipeListState {}

class RecipeListLoaded extends RecipeListState {
  final List<Recipe> recipes;
  final ViewMode viewMode;
  final String? selectedCategory;
  final String? selectedArea;
  final String searchQuery;

  const RecipeListLoaded({
    required this.recipes,
    this.viewMode = ViewMode.grid,
    this.selectedCategory,
    this.selectedArea,
    this.searchQuery = '',
  });

  RecipeListLoaded copyWith({
    List<Recipe>? recipes,
    ViewMode? viewMode,
    String? selectedCategory,
    String? selectedArea,
    String? searchQuery,
    bool clearCategory = false,
    bool clearArea = false,
  }) {
    return RecipeListLoaded(
      recipes: recipes ?? this.recipes,
      viewMode: viewMode ?? this.viewMode,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      selectedArea: clearArea ? null : (selectedArea ?? this.selectedArea),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  int get activeFilterCount {
    int count = 0;
    if (selectedCategory != null) count++;
    if (selectedArea != null) count++;
    if (searchQuery.isNotEmpty) count++;
    return count;
  }

  @override
  List<Object?> get props => [recipes, viewMode, selectedCategory, selectedArea, searchQuery];
}

class RecipeListError extends RecipeListState {
  final String message;

  const RecipeListError(this.message);

  @override
  List<Object> get props => [message];
}

class CategoriesLoaded extends RecipeListState {
  final List<String> categories;

  const CategoriesLoaded(this.categories);

  @override
  List<Object> get props => [categories];
}

class AreasLoaded extends RecipeListState {
  final List<String> areas;

  const AreasLoaded(this.areas);

  @override
  List<Object> get props => [areas];
}
