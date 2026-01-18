import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../domain/entities/recipe.dart';
import '../bloc/recipe_list/recipe_list_bloc.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_list_item.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_page.dart';

class RecipeListPage extends StatefulWidget {
  const RecipeListPage({super.key});

  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _categories = [];
  List<String> _areas = [];
  String? _selectedCategory;
  String? _selectedArea;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  void _loadFilters() {
    context.read<RecipeListBloc>().add(LoadCategoriesEvent());
    context.read<RecipeListBloc>().add(LoadAreasEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header with search
            _buildHeader(),
            // Filters
            _buildFilters(),
            // Recipe List
            Expanded(
              child: BlocConsumer<RecipeListBloc, RecipeListState>(
                listener: (context, state) {
                  if (state is CategoriesLoaded) {
                    setState(() {
                      _categories = state.categories;
                    });
                  } else if (state is AreasLoaded) {
                    setState(() {
                      _areas = state.areas;
                    });
                  }
                },
                builder: (context, state) {
                  if (state is RecipeListLoading) {
                    return _buildLoadingState(ViewMode.grid);
                  } else if (state is RecipeListLoaded) {
                    if (state.recipes.isEmpty) {
                      return EmptyStateWidget(
                        title: AppStrings.noResults,
                        message: 'Try adjusting your search or filters',
                        icon: Icons.restaurant_menu,
                        action: state.activeFilterCount > 0
                            ? ElevatedButton.icon(
                                onPressed: _clearFilters,
                                icon: const Icon(Icons.clear_all),
                                label: const Text(AppStrings.clearFilters),
                              )
                            : null,
                      );
                    }
                    return _buildRecipeList(state.recipes, state.viewMode);
                  } else if (state is RecipeListError) {
                    return ErrorStateWidget(
                      message: state.message,
                      onRetry: () {
                        if (_searchController.text.isNotEmpty) {
                          context.read<RecipeListBloc>().add(
                                SearchRecipesEvent(_searchController.text),
                              );
                        }
                      },
                    );
                  }
                  return _buildWelcomeState();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.recipesPageTitle,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              BlocBuilder<RecipeListBloc, RecipeListState>(
                builder: (context, state) {
                  return IconButton(
                    onPressed: () {
                      context.read<RecipeListBloc>().add(ToggleViewModeEvent());
                    },
                    icon: Icon(
                      state is RecipeListLoaded &&
                              state.viewMode == ViewMode.list
                          ? Icons.grid_view_rounded
                          : Icons.view_list_rounded,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.softBeige,
                      foregroundColor: AppColors.charcoal,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              prefixIcon: const Icon(Icons.search, color: AppColors.grey500),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.grey500),
                      onPressed: () {
                        _searchController.clear();
                        context.read<RecipeListBloc>().add(ClearFiltersEvent());
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() {});
              context.read<RecipeListBloc>().add(SearchRecipesEvent(value));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return BlocBuilder<RecipeListBloc, RecipeListState>(
      builder: (context, state) {
        final activeFilterCount =
            state is RecipeListLoaded ? state.activeFilterCount : 0;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (activeFilterCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$activeFilterCount',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.pureBlack,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (activeFilterCount > 0)
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text(AppStrings.clearFilters),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Category filter
                    if (_categories.isNotEmpty)
                      _buildFilterChip(
                        label: _selectedCategory ?? AppStrings.filterByCategory,
                        isSelected: _selectedCategory != null,
                        onTap: () => _showCategoryPicker(),
                        icon: Icons.category,
                      ),
                    const SizedBox(width: 8),
                    // Area filter
                    if (_areas.isNotEmpty)
                      _buildFilterChip(
                        label: _selectedArea ?? AppStrings.filterByArea,
                        isSelected: _selectedArea != null,
                        onTap: () => _showAreaPicker(),
                        icon: Icons.public,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryYellow : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryYellow : AppColors.mutedSand,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.pureBlack : AppColors.charcoal,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.pureBlack : AppColors.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeList(List<Recipe> recipes, ViewMode viewMode) {
    return RefreshIndicator(
      onRefresh: () async {
        if (_searchController.text.isNotEmpty) {
          context.read<RecipeListBloc>().add(
                SearchRecipesEvent(_searchController.text),
              );
        } else if (_selectedCategory != null) {
          context.read<RecipeListBloc>().add(
                FilterByCategoryEvent(_selectedCategory!),
              );
        } else if (_selectedArea != null) {
          context.read<RecipeListBloc>().add(
                FilterByAreaEvent(_selectedArea!),
              );
        }
        // Wait for the operation to complete
        await Future.delayed(const Duration(milliseconds: 500));
      },
      color: AppColors.primaryYellow,
      child: viewMode == ViewMode.grid
          ? _buildGridView(recipes)
          : _buildListView(recipes),
    );
  }

  Widget _buildGridView(List<Recipe> recipes) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, favState) {
            // Check if recipe is favorite
            bool isFavorite = false;
            if (favState is FavoritesLoaded) {
              isFavorite = favState.favorites.any((r) => r.id == recipe.id);
            }

            return RecipeCard(
              recipe: recipe,
              isFavorite: isFavorite,
              onTap: () => _navigateToDetail(recipe),
              onFavoriteToggle: () => _toggleFavorite(recipe, isFavorite),
            );
          },
        );
      },
    );
  }

  Widget _buildListView(List<Recipe> recipes) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: recipes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, favState) {
            bool isFavorite = false;
            if (favState is FavoritesLoaded) {
              isFavorite = favState.favorites.any((r) => r.id == recipe.id);
            }

            return RecipeListItem(
              recipe: recipe,
              isFavorite: isFavorite,
              onTap: () => _navigateToDetail(recipe),
              onFavoriteToggle: () => _toggleFavorite(recipe, isFavorite),
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingState(ViewMode viewMode) {
    return viewMode == ViewMode.grid
        ? const ShimmerGrid()
        : const ShimmerList();
  }

  Widget _buildWelcomeState() {
    return EmptyStateWidget(
      title: 'Discover Recipes',
      message: 'Search for your favorite recipes or browse by category',
      icon: Icons.restaurant,
    );
  }

  void _navigateToDetail(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailPage(recipe: recipe),
      ),
    );
  }

  void _toggleFavorite(Recipe recipe, bool isFavorite) {
    if (isFavorite) {
      context.read<FavoritesBloc>().add(RemoveFavoriteEvent(recipe.id));
    } else {
      context.read<FavoritesBloc>().add(AddFavoriteEvent(recipe));
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedArea = null;
      _searchController.clear();
    });
    context.read<RecipeListBloc>().add(ClearFiltersEvent());
  }

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _buildPickerSheet(
        title: 'Select Category',
        items: _categories,
        selectedItem: _selectedCategory,
        onSelect: (category) {
          setState(() => _selectedCategory = category);
          context.read<RecipeListBloc>().add(FilterByCategoryEvent(category));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showAreaPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _buildPickerSheet(
        title: 'Select Cuisine',
        items: _areas,
        selectedItem: _selectedArea,
        onSelect: (area) {
          setState(() => _selectedArea = area);
          context.read<RecipeListBloc>().add(FilterByAreaEvent(area));
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildPickerSheet({
    required String title,
    required List<String> items,
    required String? selectedItem,
    required Function(String) onSelect,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = item == selectedItem;
                return ListTile(
                  title: Text(
                    item,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? AppColors.primaryYellow
                          : AppColors.charcoal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primaryYellow)
                      : null,
                  onTap: () => onSelect(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
