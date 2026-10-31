import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'my_recipes_controller.freezed.dart';
part 'my_recipes_controller.g.dart';

/// Visibility filter options for the chef's recipes.
enum RecipeVisibilityFilter { all, publicOnly, privateOnly }

/// State model for the My Recipes screen.
@freezed
class MyRecipesState with _$MyRecipesState {
  const factory MyRecipesState({
    @Default(<RecipeSummary>[]) List<RecipeSummary> items,
    String? nextCursor,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
    AppFailure? loadMoreFailure,
    @Default(RecipeVisibilityFilter.all) RecipeVisibilityFilter filter,
  }) = _MyRecipesState;

  const MyRecipesState._();

  int get allCount => items.length;
  int get publicCount => items.where((r) => r.isPublic).length;
  int get privateCount => items.where((r) => !r.isPublic).length;

  List<RecipeSummary> get filteredItems => switch (filter) {
    RecipeVisibilityFilter.all => items,
    RecipeVisibilityFilter.publicOnly =>
      items.where((r) => r.isPublic).toList(),
    RecipeVisibilityFilter.privateOnly =>
      items.where((r) => !r.isPublic).toList(),
  };
}

/// Controller managing recipes owned by the active user with cursor pagination & client-side filtering.
@riverpod
class MyRecipesController extends _$MyRecipesController {
  @override
  FutureOr<MyRecipesState> build() async {
    return _fetchPage(cursor: null);
  }

  Future<MyRecipesState> _fetchPage({
    required String? cursor,
    RecipeVisibilityFilter? filter,
  }) async {
    final repo = ref.read(recipesRepositoryProvider);
    final result = await repo.listMyRecipes(cursor: cursor);
    return result.when(
      ok: (page) => MyRecipesState(
        items: page.items,
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
        filter:
            filter ??
            state.asData?.value.filter ??
            RecipeVisibilityFilter.all,
      ),
      err: (failure) => throw failure,
    );
  }

  void setFilter(RecipeVisibilityFilter filter) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(filter: filter));
  }

  Future<void> refresh() async {
    final currentFilter =
        state.asData?.value.filter ?? RecipeVisibilityFilter.all;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchPage(cursor: null, filter: currentFilter),
    );
  }

  Future<void> loadNextPage() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(
      current.copyWith(isLoadingMore: true, loadMoreFailure: null),
    );

    final repo = ref.read(recipesRepositoryProvider);
    final result = await repo.listMyRecipes(cursor: current.nextCursor);

    result.when(
      ok: (page) {
        state = AsyncValue.data(
          current.copyWith(
            items: [...current.items, ...page.items],
            nextCursor: page.nextCursor,
            hasMore: page.hasMore,
            isLoadingMore: false,
            loadMoreFailure: null,
          ),
        );
      },
      err: (failure) {
        state = AsyncValue.data(
          current.copyWith(
            isLoadingMore: false,
            loadMoreFailure: failure,
          ),
        );
      },
    );
  }
}
