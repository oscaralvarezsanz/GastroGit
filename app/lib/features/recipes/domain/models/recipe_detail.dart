import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'recipe_summary.dart';

part 'recipe_detail.freezed.dart';

/// Immutable domain model for full recipe header/detail (ADR-010).
@freezed
class RecipeDetail with _$RecipeDetail {
  const factory RecipeDetail({
    required RecipeSummary summary,
    required String defaultBranchName,
    required CommitView headCommit,
  }) = _RecipeDetail;
}
