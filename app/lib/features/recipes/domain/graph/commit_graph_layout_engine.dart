import 'dart:math' as math;
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';

/// Pure-Dart deterministic graph layout engine for multi-lane commit DAGs (ADR-013, ADR-017 §3, ADR-019).
///
/// Computes row geometry and connector segments in O(N x L) time where L is the number of active lanes.
abstract class CommitGraphLayoutEngine {
  /// Computes a list of [GraphRowLayout] for the given [commits] (in reverse-chronological order).
  static List<GraphRowLayout> computeLayout({
    required List<CommitSummaryItem> commits,
    List<BranchView> branches = const [],
    String? defaultBranchName = 'main',
  }) {
    if (commits.isEmpty) return const [];

    final commitById = {for (final c in commits) c.id: c};
    final commitByIndex = {
      for (var i = 0; i < commits.length; i++) commits[i].id: i,
    };

    // 1. Identify default branch and assign lanes
    final defaultBranch = branches.firstWhere(
      (b) => b.isDefault || b.name == defaultBranchName,
      orElse: () =>
          const BranchView(name: 'main', isDefault: true, laneIndex: 0),
    );

    final commitLaneMap = <String, int>{};
    final commitColorMap = <String, int>{};
    final branchHeads = <String>{};

    // Pre-mark named branch heads
    for (final b in branches) {
      if (b.headCommitId != null && commitById.containsKey(b.headCommitId)) {
        branchHeads.add(b.headCommitId!);
      }
    }

    // 2. Trace default branch (anchored to lane 0)
    String? currentId = defaultBranch.headCommitId;
    // If headCommitId not set, find latest commit without incoming child or first commit
    if (currentId == null || !commitById.containsKey(currentId)) {
      // Look for a commit belonging to main, or find the last commit with no parent or latest commit
      currentId = commits.first.id;
    }

    var curr = commitById[currentId];
    while (curr != null) {
      commitLaneMap[curr.id] = 0;
      commitColorMap[curr.id] = 0;
      if (curr.parentId != null && commitById.containsKey(curr.parentId)) {
        curr = commitById[curr.parentId!];
      } else {
        break;
      }
    }

    // 3. Trace other branches
    var nextFreeLane = 1;
    for (final b in branches) {
      if (b.isDefault || b.name == defaultBranchName) continue;
      final headId = b.headCommitId;
      if (headId == null || !commitById.containsKey(headId)) continue;

      final lane = b.laneIndex > 0 ? b.laneIndex : nextFreeLane++;
      var c = commitById[headId];
      while (c != null && !commitLaneMap.containsKey(c.id)) {
        commitLaneMap[c.id] = lane;
        commitColorMap[c.id] = lane % 6;
        if (c.parentId != null && commitById.containsKey(c.parentId)) {
          c = commitById[c.parentId!];
        } else {
          break;
        }
      }
    }

    // 4. Trace any remaining commits (e.g. unreferenced forks)
    for (final c in commits) {
      if (!commitLaneMap.containsKey(c.id)) {
        final lane = nextFreeLane++;
        var cur = c;
        while (true) {
          commitLaneMap[cur.id] = lane;
          commitColorMap[cur.id] = lane % 6;
          if (cur.parentId != null &&
              commitById.containsKey(cur.parentId) &&
              !commitLaneMap.containsKey(cur.parentId!)) {
            cur = commitById[cur.parentId!]!;
          } else {
            break;
          }
        }
      }
    }

    // Compute min and max row index for each lane to determine pass-through spans
    final laneMinRow = <int, int>{};
    final laneMaxRow = <int, int>{};
    var maxLaneUsed = 0;

    for (var i = 0; i < commits.length; i++) {
      final lane = commitLaneMap[commits[i].id] ?? 0;
      maxLaneUsed = math.max(maxLaneUsed, lane);
      laneMinRow[lane] = math.min(laneMinRow[lane] ?? i, i);
      laneMaxRow[lane] = math.max(laneMaxRow[lane] ?? i, i);

      // Parent may extend the lane span
      final pId = commits[i].parentId;
      if (pId != null && commitByIndex.containsKey(pId)) {
        final pRow = commitByIndex[pId]!;
        laneMaxRow[lane] = math.max(laneMaxRow[lane] ?? pRow, pRow);
      }
    }

    final totalLanesCount = maxLaneUsed + 1;

    // 5. Build GraphRowLayout for each commit
    final rows = <GraphRowLayout>[];

    for (var i = 0; i < commits.length; i++) {
      final commit = commits[i];
      final nodeLane = commitLaneMap[commit.id] ?? 0;
      final nodeColor = commitColorMap[commit.id] ?? 0;

      // Determine node type
      final GraphNodeType nodeType;
      if (commit.parentId == null) {
        nodeType = GraphNodeType.root;
      } else if (commit.isMerge) {
        nodeType = GraphNodeType.merge;
      } else if (branchHeads.contains(commit.id) ||
          i == (laneMinRow[nodeLane] ?? i)) {
        nodeType = GraphNodeType.head;
      } else {
        nodeType = GraphNodeType.normal;
      }

      final incomingEdges = <GraphEdgeSegment>[];
      final outgoingEdges = <GraphEdgeSegment>[];
      final passThroughEdges = <GraphEdgeSegment>[];

      // Incoming edge from child in the same lane
      if (i > (laneMinRow[nodeLane] ?? i)) {
        incomingEdges.add(
          GraphEdgeSegment(
            fromLane: nodeLane,
            toLane: nodeLane,
            colorIndex: nodeColor,
            startsAtNode: false,
            endsAtNode: true,
          ),
        );
      }

      // Outgoing edge to first parent
      if (commit.parentId != null) {
        final parentLane = commitLaneMap[commit.parentId] ?? nodeLane;
        outgoingEdges.add(
          GraphEdgeSegment(
            fromLane: nodeLane,
            toLane: parentLane,
            colorIndex: nodeColor,
            startsAtNode: true,
            endsAtNode: false,
          ),
        );
      }

      // Outgoing edge to merge parent
      if (commit.mergeParentId != null) {
        final mergeLane = commitLaneMap[commit.mergeParentId] ?? (nodeLane + 1);
        outgoingEdges.add(
          GraphEdgeSegment(
            fromLane: nodeLane,
            toLane: mergeLane,
            colorIndex: mergeLane % 6,
            startsAtNode: true,
            endsAtNode: false,
          ),
        );
      }

      // Pass-through rails for other lanes active across this row
      for (var l = 0; l <= maxLaneUsed; l++) {
        if (l == nodeLane) continue;
        final minR = laneMinRow[l];
        final maxR = laneMaxRow[l];
        if (minR != null && maxR != null && i >= minR && i <= maxR) {
          passThroughEdges.add(
            GraphEdgeSegment(
              fromLane: l,
              toLane: l,
              colorIndex: l % 6,
              startsAtNode: false,
              endsAtNode: false,
            ),
          );
        }
      }

      rows.add(
        GraphRowLayout(
          commitId: commit.id,
          nodeLane: nodeLane,
          nodeColorIndex: nodeColor,
          nodeType: nodeType,
          incomingEdges: incomingEdges,
          outgoingEdges: outgoingEdges,
          passThroughEdges: passThroughEdges,
          maxActiveLanes: totalLanesCount,
        ),
      );
    }

    return rows;
  }
}
