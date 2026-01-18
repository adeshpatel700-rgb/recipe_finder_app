import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/recipe.dart';
import '../../../domain/usecases/get_recipe_details.dart';

part 'recipe_detail_event.dart';
part 'recipe_detail_state.dart';

class RecipeDetailBloc extends Bloc<RecipeDetailEvent, RecipeDetailState> {
  final GetRecipeDetails getRecipeDetails;

  RecipeDetailBloc({
    required this.getRecipeDetails,
  }) : super(RecipeDetailInitial()) {
    on<LoadRecipeDetailEvent>(_onLoadRecipeDetail);
  }

  Future<void> _onLoadRecipeDetail(
    LoadRecipeDetailEvent event,
    Emitter<RecipeDetailState> emit,
  ) async {
    emit(RecipeDetailLoading());

    final result = await getRecipeDetails(GetRecipeDetailsParams(id: event.recipeId));

    result.fold(
      (failure) => emit(RecipeDetailError(failure.message)),
      (recipe) => emit(RecipeDetailLoaded(recipe)),
    );
  }
}
