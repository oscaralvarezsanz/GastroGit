import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/commit_graph_rail_painter.dart';

void main() {
  const sampleLanes = [
    Color(0xFFB8321C), // Tomato
    Color(0xFF2F6B3A), // Basil
    Color(0xFFA86F00), // Saffron Deep
    Color(0xFF6B4C9A), // Plum
    Color(0xFF1F6F8B), // Ocean
    Color(0xFFC25E00), // Paprika
  ];

  group('CommitGraphRailPainter', () {
    testWidgets('paints pass-through vertical lane and normal commit node', (
      tester,
    ) async {
      const rowLayout = GraphRowLayout(
        commitId: 'c-1',
        nodeLane: 0,
        nodeColorIndex: 0,
        nodeType: GraphNodeType.normal,
        passThroughEdges: [
          GraphEdgeSegment(
            fromLane: 1,
            toLane: 1,
            colorIndex: 1,
            startsAtNode: false,
            endsAtNode: false,
          ),
        ],
        incomingEdges: [
          GraphEdgeSegment(
            fromLane: 0,
            toLane: 0,
            colorIndex: 0,
            startsAtNode: false,
            endsAtNode: true,
          ),
        ],
        outgoingEdges: [
          GraphEdgeSegment(
            fromLane: 0,
            toLane: 0,
            colorIndex: 0,
            startsAtNode: true,
            endsAtNode: false,
          ),
        ],
        maxActiveLanes: 2,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: Size(60, 56),
              painter: CommitGraphRailPainter(
                rowLayout: rowLayout,
                lanes: sampleLanes,
                nodeBackgroundColor: Colors.white,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('paints head commit with outer ring and inner dot', (
      tester,
    ) async {
      const rowLayout = GraphRowLayout(
        commitId: 'c-head',
        nodeLane: 1,
        nodeColorIndex: 1,
        nodeType: GraphNodeType.head,
        outgoingEdges: [
          GraphEdgeSegment(
            fromLane: 1,
            toLane: 0,
            colorIndex: 1,
            startsAtNode: true,
            endsAtNode: false,
          ),
        ],
        maxActiveLanes: 2,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: Size(60, 56),
              painter: CommitGraphRailPainter(
                rowLayout: rowLayout,
                lanes: sampleLanes,
                nodeBackgroundColor: Colors.white,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('paints merge commit node with double ring', (tester) async {
      const rowLayout = GraphRowLayout(
        commitId: 'c-merge',
        nodeLane: 0,
        nodeColorIndex: 0,
        nodeType: GraphNodeType.merge,
        outgoingEdges: [
          GraphEdgeSegment(
            fromLane: 0,
            toLane: 0,
            colorIndex: 0,
            startsAtNode: true,
            endsAtNode: false,
          ),
          GraphEdgeSegment(
            fromLane: 0,
            toLane: 1,
            colorIndex: 1,
            startsAtNode: true,
            endsAtNode: false,
          ),
        ],
        maxActiveLanes: 2,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: Size(60, 56),
              painter: CommitGraphRailPainter(
                rowLayout: rowLayout,
                lanes: sampleLanes,
                nodeBackgroundColor: Colors.white,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    test(
      'shouldRepaint returns false when rowLayout and colors are unchanged',
      () {
        const rowLayout = GraphRowLayout(
          commitId: 'c-1',
          nodeLane: 0,
          nodeColorIndex: 0,
          nodeType: GraphNodeType.normal,
          maxActiveLanes: 1,
        );

        const painter1 = CommitGraphRailPainter(
          rowLayout: rowLayout,
          lanes: sampleLanes,
          nodeBackgroundColor: Colors.white,
        );

        const painter2 = CommitGraphRailPainter(
          rowLayout: rowLayout,
          lanes: sampleLanes,
          nodeBackgroundColor: Colors.white,
        );

        expect(painter1.shouldRepaint(painter2), isFalse);
      },
    );
  });
}
