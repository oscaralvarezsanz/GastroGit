import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/timeline_commit_row.dart';

void main() {
  final sampleCommit = CommitSummaryItem(
    id: 'c-1',
    hash: 'a1b2c3d4e5f6',
    message: 'Increase Guanciale to 150g — Why: Sauce was too thin last time',
    headline: 'Increase Guanciale to 150g',
    tastingNote: 'Sauce was too thin last time',
    authorHandle: 'chef_mario',
    parentId: 'c-0',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  );

  const sampleRowLayout = GraphRowLayout(
    commitId: 'c-1',
    nodeLane: 0,
    nodeColorIndex: 0,
    nodeType: GraphNodeType.head,
    maxActiveLanes: 1,
  );

  final sampleBranches = [
    const BranchView(name: 'main', isDefault: true, laneIndex: 0),
  ];

  Widget buildSubject({
    CommitSummaryItem? commit,
    GraphRowLayout? rowLayout,
    List<BranchView>? branchPills,
    bool isSelected = false,
    bool isOwner = true,
    VoidCallback? onTap,
    VoidCallback? onBranchFromHere,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: TimelineCommitRow(
          commit: commit ?? sampleCommit,
          rowLayout: rowLayout ?? sampleRowLayout,
          branchPills: branchPills ?? sampleBranches,
          isSelected: isSelected,
          isOwner: isOwner,
          onTap: onTap,
          onBranchFromHere: onBranchFromHere,
        ),
      ),
    );
  }

  group('TimelineCommitRow', () {
    testWidgets(
      'renders headline, tasting note preview, author, hash, and branch pill',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.text('Increase Guanciale to 150g'), findsOneWidget);
        expect(
          find.textContaining('Sauce was too thin last time'),
          findsOneWidget,
        );
        expect(find.textContaining('@chef_mario'), findsOneWidget);
        expect(find.byType(CommitHash), findsOneWidget);
        expect(find.byType(BranchPill), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
      },
    );

    testWidgets('triggers onTap callback when row is tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildSubject(onTap: () => tapped = true));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Increase Guanciale to 150g'));
      expect(tapped, isTrue);
    });

    testWidgets(
      'displays branch from here button when isOwner is true and triggers callback',
      (tester) async {
        var branched = false;
        await tester.pumpWidget(
          buildSubject(isOwner: true, onBranchFromHere: () => branched = true),
        );
        await tester.pumpAndSettle();

        final branchButton = find.byKey(
          const Key('timeline_row_branch_button'),
        );
        expect(branchButton, findsOneWidget);

        await tester.tap(branchButton);
        expect(branched, isTrue);
      },
    );

    testWidgets('hides branch from here button when isOwner is false', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(isOwner: false));
      await tester.pumpAndSettle();

      final branchButton = find.byKey(const Key('timeline_row_branch_button'));
      expect(branchButton, findsNothing);
    });

    testWidgets('omits tasting note preview when tastingNote is null', (
      tester,
    ) async {
      final commitWithoutNote = CommitSummaryItem(
        id: 'c-2',
        hash: 'b2c3d4e5f6a1',
        message: 'Initial recipe',
        headline: 'Initial recipe',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(buildSubject(commit: commitWithoutNote));
      await tester.pumpAndSettle();

      expect(find.text('Initial recipe'), findsOneWidget);
      expect(find.textContaining('Why:'), findsNothing);
    });
  });
}
