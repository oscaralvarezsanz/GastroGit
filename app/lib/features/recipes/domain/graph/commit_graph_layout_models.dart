import 'package:freezed_annotation/freezed_annotation.dart';

part 'commit_graph_layout_models.freezed.dart';

/// Semantic node classification in the commit DAG (ADR-013, ADR-017 §3).
enum GraphNodeType {
  /// Regular intermediate commit on a branch.
  normal,

  /// Branch head commit (topmost commit of a branch).
  head,

  /// Merge commit joining two parent branches.
  merge,

  /// Root commit without parent.
  root,
}

/// Represents a vertical line or smooth Bézier curve segment in a row's graph rail slice.
@freezed
class GraphEdgeSegment with _$GraphEdgeSegment {
  const factory GraphEdgeSegment({
    required int fromLane,
    required int toLane,
    required int colorIndex,
    required bool startsAtNode,
    required bool endsAtNode,
  }) = _GraphEdgeSegment;

  const GraphEdgeSegment._();

  /// Whether this segment curves between different lanes.
  bool get isCurve => fromLane != toLane;
}

/// Layout and geometry descriptor for a single commit row inside ListView.builder.
@freezed
class GraphRowLayout with _$GraphRowLayout {
  const factory GraphRowLayout({
    required String commitId,
    required int nodeLane,
    required int nodeColorIndex,
    required GraphNodeType nodeType,
    @Default([]) List<GraphEdgeSegment> passThroughEdges,
    @Default([]) List<GraphEdgeSegment> incomingEdges,
    @Default([]) List<GraphEdgeSegment> outgoingEdges,
    @Default(1) int maxActiveLanes,
  }) = _GraphRowLayout;
}

/// High-level summary item representing a commit in history timeline and graph views.
@freezed
class CommitSummaryItem with _$CommitSummaryItem {
  const factory CommitSummaryItem({
    required String id,
    required String hash,
    required String message,
    required String headline,
    String? tastingNote,
    String? authorId,
    String? authorHandle,
    String? parentId,
    String? mergeParentId,
    required DateTime createdAt,
    @Default(false) bool isMerge,
  }) = _CommitSummaryItem;
}
