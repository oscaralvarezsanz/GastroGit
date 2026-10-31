import 'package:freezed_annotation/freezed_annotation.dart';
import 'recipe_snapshot_view.dart';

part 'commit_detail.freezed.dart';

/// Immutable domain model for full commit detail (ADR-011, ADR-019).
@freezed
class CommitDetail with _$CommitDetail {
  const factory CommitDetail({
    required String id,
    required String recipeId,
    required String authorId,
    String? parentId,
    String? mergeParentId,
    required String hash,
    required String rawMessage,
    required String headline,
    String? tastingNote,
    required RecipeSnapshotView snapshot,
    required DateTime createdAt,
  }) = _CommitDetail;
}
