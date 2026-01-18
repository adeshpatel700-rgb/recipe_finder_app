part of 'recipe_list_bloc.dart';

abstract class RecipeListEvent extends Equatable {
  const RecipeListEvent();

  @override
  List<Object?> get props => [];
}

class SearchRecipesEvent extends RecipeListEvent {
  final String query;

  const SearchRecipesEvent(this.query);

  @override
  List<Object> get props => [query];
}

class FilterByAreaEvent extends RecipeListEvent {
  final String area;

  const FilterByAreaEvent(this.area);

  @override
  List<Object> get props => [area];
}

class FilterByCategoryEvent extends RecipeListEvent {
  final String category;

  const FilterByCategoryEvent(this.category);

  @override
  List<Object> get props => [category];
}

class ClearFiltersEvent extends RecipeListEvent {}

class LoadCategoriesEvent extends RecipeListEvent {}

class LoadAreasEvent extends RecipeListEvent {}

class ToggleViewModeEvent extends RecipeListEvent {}
