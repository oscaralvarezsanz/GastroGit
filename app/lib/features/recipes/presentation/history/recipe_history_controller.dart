import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_engine.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_history_controller.freezed.dart';
part 'recipe_history_controller.g.dart';

/// State representation for the recipe commit history DAG and timeline (ADR-013, ADR-019).
@freezed
class RecipeHistoryState with _$RecipeHistoryState {
  const factory RecipeHistoryState({
    required List<CommitSummaryItem> commits,
    required List<CommitSummaryItem> allCommits,
    required List<BranchView> branches,
    required List<GraphRowLayout> layouts,
    String? activeBranch,
    @Default(false) bool firstParentOnly,
    String? selectedCommitHash,
    String? nextCursor,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
  }) = _RecipeHistoryState;
}

/// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
@riverpod
class RecipeHistoryController extends _$RecipeHistoryController {
  @override
  Future<RecipeHistoryState> build(String owner, String slug) async {
    final repo = ref.watch(commitsRepositoryProvider);
    final result = await repo.getRecipeHistory(
      ownerHandle: owner,
      recipeSlug: slug,
    );

    return result.when(
      ok: (page) {
        final layouts = CommitGraphLayoutEngine.computeLayout(
          commits: page.commits,
          branches: page.branches,
        );

        return RecipeHistoryState(
          commits: page.commits,
          allCommits: page.commits,
          branches: page.branches,
          layouts: layouts,
          selectedCommitHash: page.commits.firstOrNull?.hash,
          nextCursor: page.nextCursor,
          hasMore: page.hasMore,
        );
      },
      err: (failure) => throw failure,
    );
  }

  /// Sets the currently inspected commit hash for two-pane desktop views.
  void selectCommit(String? hash) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedCommitHash: hash));
  }

  /// Filters timeline to a specific variant branch (or null for all variants).
  Future<void> filterByBranch(String? branch) async {
    final current = state.value;
    if (current == null || current.activeBranch == branch) return;

    state = const AsyncLoading();

    final repo = ref.read(commitsRepositoryProvider);
    final result = await repo.getRecipeHistory(
      ownerHandle: owner,
      recipeSlug: slug,
      branch: branch,
    );

    state = result.when(
      ok: (page) {
        final layouts = CommitGraphLayoutEngine.computeLayout(
          commits: page.commits,
          branches: page.branches,
        );

        return AsyncData(
          RecipeHistoryState(
            commits: page.commits,
            allCommits: page.commits,
            branches: page.branches,
            layouts: layouts,
            activeBranch: branch,
            firstParentOnly: false,
            selectedCommitHash: page.commits.firstOrNull?.hash,
            nextCursor: page.nextCursor,
            hasMore: page.hasMore,
          ),
        );
      },
      err: (failure) => AsyncError(failure, StackTrace.current),
    );
  }

  /// Toggles between full multi-lane DAG and linear first-parent-only history.
  Future<void> toggleFirstParentOnly() async {
    final current = state.value;
    if (current == null) return;

    final nextFirstParentOnly = !current.firstParentOnly;

    if (nextFirstParentOnly) {
      // Find head commit for linear history
      final commitMap = {for (final c in current.allCommits) c.id: c};
      String? headId;

      if (current.activeBranch != null) {
        final b = current.branches.firstWhere(
          (br) => br.name == current.activeBranch,
          orElse: () => current.branches.first,
        );
        headId = b.headCommitId;
      } else {
        final defB = current.branches.firstWhere(
          (br) => br.isDefault,
          orElse: () => current.branches.first,
        );
        headId = defB.headCommitId;
      }

      headId ??= current.allCommits.firstOrNull?.id;

      final linearCommits = <CommitSummaryItem>[];
      var cur = headId != null ? commitMap[headId] : null;
      while (cur != null) {
        linearCommits.add(cur);
        if (cur.parentId != null && commitMap.containsKey(cur.parentId)) {
          cur = commitMap[cur.parentId!];
        } else {
          break;
        }
      }

      final linearLayouts = CommitGraphLayoutEngine.computeLayout(
        commits: linearCommits,
        branches: current.branches,
      );

      state = AsyncData(
        current.copyWith(
          commits: linearCommits,
          layouts: linearLayouts,
          firstParentOnly: true,
          selectedCommitHash: linearCommits.firstOrNull?.hash,
        ),
      );
    } else {
      // Restore all commits
      final fullLayouts = CommitGraphLayoutEngine.computeLayout(
        commits: current.allCommits,
        branches: current.branches,
      );

      state = AsyncData(
        current.copyWith(
          commits: current.allCommits,
          layouts: fullLayouts,
          firstParentOnly: false,
          selectedCommitHash: current.allCommits.firstOrNull?.hash,
        ),
      );
    }
  }

  /// Loads next page of commits via cursor pagination.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final repo = ref.read(commitsRepositoryProvider);
    final result = await repo.getRecipeHistory(
      ownerHandle: owner,
      recipeSlug: slug,
      branch: current.activeBranch,
      cursor: current.nextCursor,
    );

    result.when(
      ok: (page) {
        final updatedAllCommits = [...current.allCommits, ...page.commits];
        final updatedCommits = current.firstParentOnly
            ? current.commits
            : updatedAllCommits;

        final layouts = CommitGraphLayoutEngine.computeLayout(
          commits: updatedCommits,
          branches: current.branches,
        );

        state = AsyncData(
          current.copyWith(
            commits: updatedCommits,
            allCommits: updatedAllCommits,
            layouts: layouts,
            nextCursor: page.nextCursor,
            hasMore: page.hasMore,
            isLoadingMore: false,
          ),
        );
      },
      err: (failure) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      },
    );
  }
}
