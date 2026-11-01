import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/data/mappers/recipe_dto_mapper.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

void main() {
  group('CommitGraphLayoutModels', () {
    test('GraphEdgeSegment creates properly with properties', () {
      const segment = GraphEdgeSegment(
        fromLane: 1,
        toLane: 0,
        colorIndex: 1,
        startsAtNode: true,
        endsAtNode: false,
      );

      expect(segment.fromLane, equals(1));
      expect(segment.toLane, equals(0));
      expect(segment.colorIndex, equals(1));
      expect(segment.startsAtNode, isTrue);
      expect(segment.endsAtNode, isFalse);
      expect(segment.isCurve, isTrue);
    });

    test('GraphRowLayout holds commit geometry and edge lists', () {
      const row = GraphRowLayout(
        commitId: 'c-1',
        nodeLane: 0,
        nodeColorIndex: 0,
        nodeType: GraphNodeType.head,
        passThroughEdges: [],
        incomingEdges: [],
        outgoingEdges: [
          GraphEdgeSegment(
            fromLane: 0,
            toLane: 0,
            colorIndex: 0,
            startsAtNode: true,
            endsAtNode: false,
          ),
        ],
        maxActiveLanes: 1,
      );

      expect(row.commitId, equals('c-1'));
      expect(row.nodeLane, equals(0));
      expect(row.nodeType, equals(GraphNodeType.head));
      expect(row.outgoingEdges.length, equals(1));
    });

    test(
      'CommitSummaryResponse maps to CommitSummaryItem with tasting note parsing',
      () {
        final now = DateTime.now();
        final response = CommitSummaryResponse(
          id: 'c-10',
          recipeId: 'rec-1',
          authorId: 'user-1',
          commitHash: 'a1b2c3d4e5f6',
          message:
              'Increase Guanciale to 150g — Why: Sauce was too thin last time',
          parentId: 'c-9',
          mergeParentId: 'c-8',
          createdAt: now,
        );

        final item = response.toDomain(authorHandle: 'chef_mario');

        expect(item.id, equals('c-10'));
        expect(item.hash, equals('a1b2c3d4e5f6'));
        expect(item.authorHandle, equals('chef_mario'));
        expect(item.headline, equals('Increase Guanciale to 150g'));
        expect(item.tastingNote, equals('Sauce was too thin last time'));
        expect(item.parentId, equals('c-9'));
        expect(item.mergeParentId, equals('c-8'));
        expect(item.isMerge, isTrue);
      },
    );
  });
}
