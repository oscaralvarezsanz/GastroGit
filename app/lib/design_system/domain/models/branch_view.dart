import 'package:freezed_annotation/freezed_annotation.dart';

part 'branch_view.freezed.dart';

/// Immutable presentation model for a branch pill / lane (ADR-012).
@freezed
class BranchView with _$BranchView {
  const factory BranchView({
    required String name,
    @Default(false) bool isDefault,
    @Default(0) int laneIndex,
    String? headCommitId,
  }) = _BranchView;
}
