import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'explore_controller.freezed.dart';
part 'explore_controller.g.dart';

/// State representation of the Explore feed.
@freezed
class ExploreFeedState with _$ExploreFeedState {
  const factory ExploreFeedState({
    @Default('') String query,
    @Default(<RecipeSummary>[]) List<RecipeSummary> items,
    String? nextCursor,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
    AppFailure? loadMoreFailure,
  }) = _ExploreFeedState;
}

/// Controller managing the Explore feed search, pagination, and refresh states.
@riverpod
class ExploreController extends _$ExploreController {
  @override
  FutureOr<ExploreFeedState> build() async {
    return _fetchPage(query: '', cursor: null);
  }

  Future<ExploreFeedState> _fetchPage({
    required String query,
    required String? cursor,
  }) async {
    final repo = ref.read(exploreRepositoryProvider);
    final result = await repo.exploreRecipes(
      query: query.isEmpty ? null : query,
      cursor: cursor,
    );
    return result.when(
      ok: (page) => ExploreFeedState(
        query: query,
        items: page.items,
        nextCursor: page.nextCursor,
        hasMore: page.hasMore,
      ),
      err: (failure) => throw failure,
    );
  }

  /// Sets active search query and resets pagination.
  Future<void> setQuery(String q) async {
    final trimmed = q.trim();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchPage(query: trimmed, cursor: null),
    );
  }

  /// Refreshes the feed using the active query from the beginning.
  Future<void> refresh() async {
    final currentQuery = state.asData?.value.query ?? '';
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchPage(query: currentQuery, cursor: null),
    );
  }

  /// Loads the next page via cursor pagination without wiping existing items on error.
  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(
      current.copyWith(isLoadingMore: true, loadMoreFailure: null),
    );

    final repo = ref.read(exploreRepositoryProvider);
    final result = await repo.exploreRecipes(
      query: current.query.isEmpty ? null : current.query,
      cursor: current.nextCursor,
    );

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
