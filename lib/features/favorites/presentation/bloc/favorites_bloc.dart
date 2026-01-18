import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/usecases/add_favorite.dart';
import '../../domain/usecases/check_is_favorite.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/remove_favorite.dart';

part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final AddFavorite addFavorite;
  final RemoveFavorite removeFavorite;
  final GetFavorites getFavorites;
  final CheckIsFavorite checkIsFavorite;

  FavoritesBloc({
    required this.addFavorite,
    required this.removeFavorite,
    required this.getFavorites,
    required this.checkIsFavorite,
  }) : super(FavoritesInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<AddFavoriteEvent>(_onAddFavorite);
    on<RemoveFavoriteEvent>(_onRemoveFavorite);
    on<CheckFavoriteStatusEvent>(_onCheckFavoriteStatus);
  }

  Future<void> _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(FavoritesLoading());

    final result = await getFavorites(NoParams());

    result.fold(
      (failure) => emit(FavoritesError(failure.message)),
      (favorites) => emit(FavoritesLoaded(favorites)),
    );
  }

  Future<void> _onAddFavorite(
    AddFavoriteEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await addFavorite(AddFavoriteParams(recipe: event.recipe));

    result.fold(
      (failure) => emit(FavoritesError(failure.message)),
      (_) {
        // Reload favorites after adding
        add(LoadFavoritesEvent());
        emit(FavoriteStatusChanged(true));
      },
    );
  }

  Future<void> _onRemoveFavorite(
    RemoveFavoriteEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await removeFavorite(RemoveFavoriteParams(recipeId: event.recipeId));

    result.fold(
      (failure) => emit(FavoritesError(failure.message)),
      (_) {
        // Reload favorites after removing
        add(LoadFavoritesEvent());
        emit(FavoriteStatusChanged(false));
      },
    );
  }

  Future<void> _onCheckFavoriteStatus(
    CheckFavoriteStatusEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await checkIsFavorite(CheckIsFavoriteParams(recipeId: event.recipeId));

    result.fold(
      (failure) => emit(FavoritesError(failure.message)),
      (isFavorite) => emit(FavoriteStatusLoaded(isFavorite)),
    );
  }
}
