import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';
import 'package:gastrogit/features/recipes/domain/services/display_scaling_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'commit_detail_controller.freezed.dart';
part 'commit_detail_controller.g.dart';

/// State of the historical commit view.
@freezed
class CommitDetailState with _$CommitDetailState {
  const factory CommitDetailState({
    required CommitDetail commit,
    CommitDetail? parentCommit,
    CulinaryVisualDiff? diff,
    @Default(1.0) double multiplier,
    required int servings,
    @Default(false) bool isBakersPercentageActive,
  }) = _CommitDetailState;

  const CommitDetailState._();

  RecipeSnapshotView get scaledSnapshot =>
      DisplayScalingService.scaleByMultiplier(commit.snapshot, multiplier);

  Map<String, double> get bakersPercentages => isBakersPercentageActive
      ? DisplayScalingService.computeBakersPercentages(commit.snapshot.ingredients)
      : const {};

  bool get hasMassAnchor =>
      DisplayScalingService.computeBakersPercentages(commit.snapshot.ingredients)
          .isNotEmpty;
}

/// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
@riverpod
class CommitDetailController extends _$CommitDetailController {
  @override
  FutureOr<CommitDetailState> build(
    String owner,
    String slug,
    String hash,
  ) async {
    final commitsRepo = ref.watch(commitsRepositoryProvider);

    final commitRes = await commitsRepo.getCommit(
      ownerHandle: owner,
      recipeSlug: slug,
      commitHash: hash,
    );
    final commit = switch (commitRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    CommitDetail? parentCommit;
    CulinaryVisualDiff? diff;

    if (commit.parentId != null) {
      final parentRes = await commitsRepo.getCommit(
        ownerHandle: owner,
        recipeSlug: slug,
        commitHash: commit.parentId!,
      );
      if (parentRes case Ok(:final value)) {
        parentCommit = value;
        diff = CulinarySnapshotComparator.compare(
          value.snapshot,
          commit.snapshot,
        );
      }
    }

    return CommitDetailState(
      commit: commit,
      parentCommit: parentCommit,
      diff: diff,
      multiplier: 1.0,
      servings: commit.snapshot.metadata.servings,
    );
  }

  void setMultiplier(double multiplier) {
    final current = state.valueOrNull;
    if (current == null) return;
    final newServings = (current.commit.snapshot.metadata.servings * multiplier)
        .round()
        .clamp(1, 9999);
    state = AsyncData(
      current.copyWith(
        multiplier: multiplier,
        servings: newServings,
      ),
    );
  }

  void setServings(int newServings) {
    final current = state.valueOrNull;
    if (current == null) return;
    final base = current.commit.snapshot.metadata.servings;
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
        servings: current.commit.snapshot.metadata.servings,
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
}
