import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_engine.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockCommitsRepository extends Mock implements CommitsRepository {}

class _TestAuthController extends AuthController {
  @override
  AuthState build() => const AuthState.guest();
}

void main() {
  group('HistoryGraphPerformanceTest', () {
    late MockCommitsRepository mockCommitsRepo;
    late List<CommitSummaryItem> syntheticCommits;
    late List<BranchView> syntheticBranches;

    setUp(() {
      mockCommitsRepo = MockCommitsRepository();

      // Generate a realistic 1,000-commit DAG with 4 active branches:
      // main (lane 0), exp/spicy (lane 1), exp/vegan (lane 2), exp/fast (lane 3)
      final commits = <CommitSummaryItem>[];
      var prevMain = 'c-0';

      commits.add(
        CommitSummaryItem(
          id: 'c-0',
          hash: 'hash-0000',
          message: 'Root iteration',
          headline: 'Root iteration',
          createdAt: DateTime(2025, 1, 1),
        ),
      );

      for (var i = 1; i <= 999; i++) {
        final id = 'c-$i';
        final hash = 'hash-${i.toString().padLeft(4, '0')}';
        final parentId = (i % 25 == 0 && i > 50) ? 'c-${i - 20}' : prevMain;
        final mergeParentId = (i % 100 == 0 && i > 100) ? 'c-${i - 40}' : null;

        commits.add(
          CommitSummaryItem(
            id: id,
            hash: hash,
            message:
                'Iteration $i — Why: Optimization and tasting iteration $i',
            headline: 'Iteration $i',
            tastingNote: 'Optimization and tasting iteration $i',
            parentId: parentId,
            mergeParentId: mergeParentId,
            isMerge: mergeParentId != null,
            createdAt: DateTime(2025, 1, 1).add(Duration(hours: i)),
          ),
        );

        if (i % 3 != 0) {
          prevMain = id;
        }
      }

      // Reverse-chronological order (newest first)
      syntheticCommits = commits.reversed.toList();

      syntheticBranches = const [
        BranchView(
          name: 'main',
          isDefault: true,
          laneIndex: 0,
          headCommitId: 'c-999',
        ),
        BranchView(
          name: 'exp/spicy',
          isDefault: false,
          laneIndex: 1,
          headCommitId: 'c-975',
        ),
        BranchView(
          name: 'exp/vegan',
          isDefault: false,
          laneIndex: 2,
          headCommitId: 'c-950',
        ),
        BranchView(
          name: 'exp/fast',
          isDefault: false,
          laneIndex: 3,
          headCommitId: 'c-925',
        ),
      ];

      when(
        () => mockCommitsRepo.getRecipeHistory(
          ownerHandle: any(named: 'ownerHandle'),
          recipeSlug: any(named: 'recipeSlug'),
          branch: any(named: 'branch'),
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CommitHistoryPage(
            commits: syntheticCommits,
            branches: syntheticBranches,
            hasMore: false,
          ),
        ),
      );
    });

    test('O(N) layout computation for 1,000 commits completes under 50 ms', () {
      final stopwatch = Stopwatch()..start();
      final layouts = CommitGraphLayoutEngine.computeLayout(
        commits: syntheticCommits,
        branches: syntheticBranches,
      );
      stopwatch.stop();

      expect(layouts.length, equals(1000));
      expect(stopwatch.elapsedMilliseconds, lessThan(50));
    });

    testWidgets(
      'pumps 1,000 commits in ListView.builder, flings 5,000px without overflow or frame exceptions',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
              authControllerProvider.overrideWith(() => _TestAuthController()),
            ],
            child: MaterialApp(
              theme: GastroTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const RecipeHistoryScreen(
                owner: 'oscar',
                slug: 'carbonara-clasica',
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify initial window renders only a small subset of CustomPaint row painters (virtualization)
        final initialPainters = tester.widgetList<CustomPaint>(
          find.byType(CustomPaint),
        );
        expect(initialPainters.length, lessThan(35));

        // Fast fling scroll by 5,000 px
        await tester.fling(find.byType(ListView), const Offset(0, -5000), 2000);
        await tester.pumpAndSettle();

        // Zero build exceptions, and row count still virtualized
        final postFlingPainters = tester.widgetList<CustomPaint>(
          find.byType(CustomPaint),
        );
        expect(postFlingPainters.length, lessThan(35));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
