part of 'favorites_bloc.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object> get props => [];
}

class LoadFavoritesEvent extends FavoritesEvent {}

class AddFavoriteEvent extends FavoritesEvent {
  final Recipe recipe;

  const AddFavoriteEvent(this.recipe);

  @override
  List<Object> get props => [recipe];
}

class RemoveFavoriteEvent extends FavoritesEvent {
  final String recipeId;

  const RemoveFavoriteEvent(this.recipeId);

  @override
  List<Object> get props => [recipeId];
}

class CheckFavoriteStatusEvent extends FavoritesEvent {
  final String recipeId;

  const CheckFavoriteStatusEvent(this.recipeId);

  @override
  List<Object> get props => [recipeId];
}
