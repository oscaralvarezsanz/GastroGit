import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_engine.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';

void main() {
  group('CommitGraphLayoutEngine', () {
    test('computes empty layout for empty commits list', () {
      final rows = CommitGraphLayoutEngine.computeLayout(commits: []);
      expect(rows, isEmpty);
    });

    test('computes single root/head commit layout on lane 0', () {
      final c1 = CommitSummaryItem(
        id: 'c-1',
        hash: 'hash-1',
        message: 'Initial commit',
        headline: 'Initial commit',
        createdAt: DateTime(2026, 1, 1),
      );

      final rows = CommitGraphLayoutEngine.computeLayout(commits: [c1]);

      expect(rows.length, equals(1));
      expect(rows[0].commitId, equals('c-1'));
      expect(rows[0].nodeLane, equals(0));
      expect(rows[0].nodeType, equals(GraphNodeType.root));
      expect(rows[0].passThroughEdges, isEmpty);
      expect(rows[0].incomingEdges, isEmpty);
      expect(rows[0].outgoingEdges, isEmpty);
    });

    test('computes linear 3-commit history anchored on lane 0', () {
      final c1 = CommitSummaryItem(
        id: 'c-1',
        hash: 'hash-1',
        message: 'Initial recipe',
        headline: 'Initial recipe',
        parentId: null,
        createdAt: DateTime(2026, 1, 1),
      );
      final c2 = CommitSummaryItem(
        id: 'c-2',
        hash: 'hash-2',
        message: 'Add pepper',
        headline: 'Add pepper',
        parentId: 'c-1',
        createdAt: DateTime(2026, 1, 2),
      );
      final c3 = CommitSummaryItem(
        id: 'c-3',
        hash: 'hash-3',
        message: 'More cheese',
        headline: 'More cheese',
        parentId: 'c-2',
        createdAt: DateTime(2026, 1, 3),
      );

      final rows = CommitGraphLayoutEngine.computeLayout(
        commits: [c3, c2, c1],
        branches: const [
          BranchView(name: 'main', isDefault: true, laneIndex: 0),
        ],
      );

      expect(rows.length, equals(3));

      // c3 (head on lane 0)
      expect(rows[0].commitId, equals('c-3'));
      expect(rows[0].nodeLane, equals(0));
      expect(rows[0].nodeType, equals(GraphNodeType.head));
      expect(rows[0].outgoingEdges.length, equals(1));
      expect(rows[0].outgoingEdges.first.fromLane, equals(0));
      expect(rows[0].outgoingEdges.first.toLane, equals(0));

      // c2 (normal intermediate on lane 0)
      expect(rows[1].commitId, equals('c-2'));
      expect(rows[1].nodeLane, equals(0));
      expect(rows[1].nodeType, equals(GraphNodeType.normal));
      expect(rows[1].incomingEdges.length, equals(1));
      expect(rows[1].outgoingEdges.length, equals(1));

      // c1 (root on lane 0)
      expect(rows[2].commitId, equals('c-1'));
      expect(rows[2].nodeLane, equals(0));
      expect(rows[2].nodeType, equals(GraphNodeType.root));
      expect(rows[2].incomingEdges.length, equals(1));
      expect(rows[2].outgoingEdges, isEmpty);
    });

    test(
      'Carbonara 4-commit DAG layout assigns distinct lanes and outgoing curves',
      () {
        // Carbonara DAG:
        // c1: root on main
        // c2: on main (parent c1)
        // c3: on exp/more-pepper (parent c1)
        // c4: on exp/grana-padano-40 (parent c2)
        final c1 = CommitSummaryItem(
          id: 'c-1',
          hash: 'h-1',
          message: 'Authentic Carbonara',
          headline: 'Authentic Carbonara',
          createdAt: DateTime(2026, 1, 1),
        );
        final c2 = CommitSummaryItem(
          id: 'c-2',
          hash: 'h-2',
          message: 'Crisp guanciale',
          headline: 'Crisp guanciale',
          parentId: 'c-1',
          createdAt: DateTime(2026, 1, 2),
        );
        final c3 = CommitSummaryItem(
          id: 'c-3',
          hash: 'h-3',
          message: 'More black pepper',
          headline: 'More black pepper',
          parentId: 'c-1',
          createdAt: DateTime(2026, 1, 3),
        );
        final c4 = CommitSummaryItem(
          id: 'c-4',
          hash: 'h-4',
          message: 'Blend Grana Padano 40%',
          headline: 'Blend Grana Padano 40%',
          parentId: 'c-2',
          createdAt: DateTime(2026, 1, 4),
        );

        final branches = const [
          BranchView(
            name: 'main',
            isDefault: true,
            laneIndex: 0,
            headCommitId: 'c-2',
          ),
          BranchView(
            name: 'exp/more-pepper',
            isDefault: false,
            laneIndex: 1,
            headCommitId: 'c-3',
          ),
          BranchView(
            name: 'exp/grana-padano-40',
            isDefault: false,
            laneIndex: 2,
            headCommitId: 'c-4',
          ),
        ];

        // Commits ordered reverse-chronologically: c4, c3, c2, c1
        final rows = CommitGraphLayoutEngine.computeLayout(
          commits: [c4, c3, c2, c1],
          branches: branches,
        );

        expect(rows.length, equals(4));

        // Row 0: c4 on exp/grana-padano-40 (lane 2)
        final row4 = rows[0];
        expect(row4.commitId, equals('c-4'));
        expect(row4.nodeLane, equals(2));
        expect(row4.nodeType, equals(GraphNodeType.head));
        // Outgoing fork curve to c2 on lane 0
        final c4Outgoing = row4.outgoingEdges;
        expect(
          c4Outgoing.any(
            (e) => e.fromLane == 2 && e.toLane == 0 && e.startsAtNode,
          ),
          isTrue,
        );

        // Row 1: c3 on exp/more-pepper (lane 1)
        final row3 = rows[1];
        expect(row3.commitId, equals('c-3'));
        expect(row3.nodeLane, equals(1));
        expect(row3.nodeType, equals(GraphNodeType.head));

        // Row 2: c2 on main (lane 0)
        final row2 = rows[2];
        expect(row2.commitId, equals('c-2'));
        expect(row2.nodeLane, equals(0));
        expect(row2.nodeType, equals(GraphNodeType.head)); // Head of main

        // Row 3: c1 root on main (lane 0)
        final row1 = rows[3];
        expect(row1.commitId, equals('c-1'));
        expect(row1.nodeLane, equals(0));
        expect(row1.nodeType, equals(GraphNodeType.root));

        // Main line commits remain on lane 0
        expect(row2.nodeLane, equals(0));
        expect(row1.nodeLane, equals(0));
      },
    );

    test('Diamond merge DAG layout connects two parent edges', () {
      // c1 -> c2 & c3 -> c4 merge (parentId = c2, mergeParentId = c3)
      final c1 = CommitSummaryItem(
        id: 'c-1',
        hash: 'h-1',
        message: 'Base recipe',
        headline: 'Base recipe',
        createdAt: DateTime(2026, 1, 1),
      );
      final c2 = CommitSummaryItem(
        id: 'c-2',
        hash: 'h-2',
        message: 'Main tweak',
        headline: 'Main tweak',
        parentId: 'c-1',
        createdAt: DateTime(2026, 1, 2),
      );
      final c3 = CommitSummaryItem(
        id: 'c-3',
        hash: 'h-3',
        message: 'Side branch tweak',
        headline: 'Side branch tweak',
        parentId: 'c-1',
        createdAt: DateTime(2026, 1, 3),
      );
      final c4 = CommitSummaryItem(
        id: 'c-4',
        hash: 'h-4',
        message: 'Merge side branch into main',
        headline: 'Merge side branch into main',
        parentId: 'c-2',
        mergeParentId: 'c-3',
        isMerge: true,
        createdAt: DateTime(2026, 1, 4),
      );

      final branches = const [
        BranchView(
          name: 'main',
          isDefault: true,
          laneIndex: 0,
          headCommitId: 'c-4',
        ),
        BranchView(
          name: 'exp/tweak',
          isDefault: false,
          laneIndex: 1,
          headCommitId: 'c-3',
        ),
      ];

      final rows = CommitGraphLayoutEngine.computeLayout(
        commits: [c4, c3, c2, c1],
        branches: branches,
      );

      expect(rows.length, equals(4));

      // c4 is merge commit on lane 0
      final row4 = rows[0];
      expect(row4.commitId, equals('c-4'));
      expect(row4.nodeLane, equals(0));
      expect(row4.nodeType, equals(GraphNodeType.merge));

      // Two outgoing edges: primary parent (lane 0) and merge parent curve (lane 0 to lane 1)
      expect(row4.outgoingEdges.length, equals(2));
      expect(
        row4.outgoingEdges.any((e) => e.fromLane == 0 && e.toLane == 0),
        isTrue,
      );
      expect(
        row4.outgoingEdges.any(
          (e) => e.fromLane == 0 && e.toLane == 1 && e.isCurve,
        ),
        isTrue,
      );
    });
  });
}
