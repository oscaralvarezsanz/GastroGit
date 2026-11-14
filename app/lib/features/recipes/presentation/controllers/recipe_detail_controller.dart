import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/display_scaling_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_detail_controller.freezed.dart';
part 'recipe_detail_controller.g.dart';

/// State of the recipe detail view.
@freezed
class RecipeDetailState with _$RecipeDetailState {
  const factory RecipeDetailState({
    required RecipeDetail recipe,
    required List<BranchView> branches,
    required BranchView activeBranch,
    required CommitDetail headCommit,
    @Default(1.0) double multiplier,
    required int servings,
    @Default(false) bool isBakersPercentageActive,
    @Default(false) bool isMutating,
  }) = _RecipeDetailState;

  const RecipeDetailState._();

  RecipeSnapshotView get scaledSnapshot =>
      DisplayScalingService.scaleByMultiplier(headCommit.snapshot, multiplier);

  Map<String, double> get bakersPercentages => isBakersPercentageActive
      ? DisplayScalingService.computeBakersPercentages(
          headCommit.snapshot.ingredients,
        )
      : const {};

  bool get hasMassAnchor => DisplayScalingService.computeBakersPercentages(
    headCommit.snapshot.ingredients,
  ).isNotEmpty;
}

/// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
@riverpod
class RecipeDetailController extends _$RecipeDetailController {
  @override
  FutureOr<RecipeDetailState> build(
    String owner,
    String slug, [
    String? branch,
  ]) async {
    final recipesRepo = ref.watch(recipesRepositoryProvider);
    final branchesRepo = ref.watch(branchesRepositoryProvider);
    final commitsRepo = ref.watch(commitsRepositoryProvider);

    final recipeRes = await recipesRepo.getRecipe(
      ownerHandle: owner,
      recipeSlug: slug,
    );
    final recipe = switch (recipeRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    final branchesRes = await branchesRepo.listBranches(
      ownerHandle: owner,
      recipeSlug: slug,
    );
    final rawBranches = switch (branchesRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    final branches = rawBranches.map((b) {
      final isDefault = b.isDefault || b.name == recipe.defaultBranchName;
      return isDefault ? b.copyWith(isDefault: true) : b;
    }).toList();

    final activeBranch = branch != null
        ? branches.firstWhere(
            (b) => b.name == branch,
            orElse: () => branches.firstWhere(
              (b) => b.isDefault || b.name == recipe.defaultBranchName,
              orElse: () => branches.first,
            ),
          )
        : branches.firstWhere(
            (b) => b.isDefault || b.name == recipe.defaultBranchName,
            orElse: () => branches.first,
          );

    final commitRef =
        (activeBranch.isDefault ||
            activeBranch.name == recipe.defaultBranchName)
        ? recipe.headCommit.hash
        : (activeBranch.headCommitId ?? recipe.headCommit.hash);
    final commitRes = await commitsRepo.getCommit(
      ownerHandle: owner,
      recipeSlug: slug,
      commitHash: commitRef,
    );
    final headCommit = switch (commitRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    return RecipeDetailState(
      recipe: recipe,
      branches: branches,
      activeBranch: activeBranch,
      headCommit: headCommit,
      multiplier: 1.0,
      servings: headCommit.snapshot.metadata.servings,
    );
  }

  void setMultiplier(double multiplier) {
    final current = state.valueOrNull;
    if (current == null) return;
    final newServings =
        (current.headCommit.snapshot.metadata.servings * multiplier)
            .round()
            .clamp(1, 9999);
    state = AsyncData(
      current.copyWith(multiplier: multiplier, servings: newServings),
    );
  }

  void setServings(int newServings) {
    final current = state.valueOrNull;
    if (current == null) return;
    final base = current.headCommit.snapshot.metadata.servings;
    final newMultiplier = base > 0 ? newServings / base : 1.0;
    state = AsyncData(
      current.copyWith(
        multiplier: double.parse(newMultiplier.toStringAsFixed(2)),
        servings: newServings.clamp(1, 9999),
      ),
    );
  }

  void resetScaling() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        multiplier: 1.0,
        servings: current.headCommit.snapshot.metadata.servings,
      ),
    );
  }

  void toggleBakersPercentage() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        isBakersPercentageActive: !current.isBakersPercentageActive,
      ),
    );
  }

  Future<void> switchBranch(String branchName) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final targetBranch = current.branches.firstWhere(
      (b) => b.name == branchName,
    );
    state = const AsyncLoading();
    try {
      final commitRef =
          (targetBranch.isDefault ||
              targetBranch.name == current.recipe.defaultBranchName)
          ? current.recipe.headCommit.hash
          : (targetBranch.headCommitId ?? current.recipe.headCommit.hash);
      final commitsRepo = ref.read(commitsRepositoryProvider);
      final commitRes = await commitsRepo.getCommit(
        ownerHandle: owner,
        recipeSlug: slug,
        commitHash: commitRef,
      );
      final newHeadCommit = switch (commitRes) {
        Ok(:final value) => value,
        Err(:final error) => throw error,
      };

      state = AsyncData(
        current.copyWith(
          activeBranch: targetBranch,
          headCommit: newHeadCommit,
          multiplier: 1.0,
          servings: newHeadCommit.snapshot.metadata.servings,
        ),
      );
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<bool> toggleVisibility() async {
    final current = state.valueOrNull;
    if (current == null) return false;
    final targetPublic = !current.recipe.summary.isPublic;
    final recipesRepo = ref.read(recipesRepositoryProvider);
    final res = await recipesRepo.updateVisibility(
      ownerHandle: owner,
      recipeSlug: slug,
      isPublic: targetPublic,
    );
    return switch (res) {
      Ok(:final value) => () {
        state = AsyncData(current.copyWith(recipe: value));
        return true;
      }(),
      Err() => false,
    };
  }

  Future<bool> deleteRecipe() async {
    final recipesRepo = ref.read(recipesRepositoryProvider);
    final res = await recipesRepo.deleteRecipe(
      ownerHandle: owner,
      recipeSlug: slug,
    );
    return switch (res) {
      Ok() => true,
      Err() => false,
    };
  }
}
