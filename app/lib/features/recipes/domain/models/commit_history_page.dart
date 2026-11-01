import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';

part 'commit_history_page.freezed.dart';

/// Immutable domain model for a paginated history graph segment (ADR-013, ADR-019).
@freezed
class CommitHistoryPage with _$CommitHistoryPage {
  const factory CommitHistoryPage({
    required List<CommitSummaryItem> commits,
    required List<BranchView> branches,
    String? nextCursor,
    required bool hasMore,
  }) = _CommitHistoryPage;
}
