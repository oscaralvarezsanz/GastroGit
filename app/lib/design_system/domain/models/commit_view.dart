import 'package:freezed_annotation/freezed_annotation.dart';

part 'commit_view.freezed.dart';

/// Immutable presentation model for a commit node (ADR-011).
@freezed
class CommitView with _$CommitView {
  const factory CommitView({
    required String hash,
    required String message,
    String? authorHandle,
    String? authorName,
    required DateTime createdAt,
    @Default(false) bool isMerge,
  }) = _CommitView;
}
