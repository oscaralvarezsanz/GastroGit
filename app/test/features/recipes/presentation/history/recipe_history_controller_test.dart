import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockCommitsRepository extends Mock implements CommitsRepository {}

void main() {
  group('RecipeHistoryController', () {
    late MockCommitsRepository mockCommitsRepo;

    final c1 = CommitSummaryItem(
      id: 'c-1',
      hash: 'h-1',
      message: 'Initial recipe',
      headline: 'Initial recipe',
      createdAt: DateTime(2026, 1, 1),
    );

    final c2 = CommitSummaryItem(
      id: 'c-2',
      hash: 'h-2',
      message: 'Second commit',
      headline: 'Second commit',
      parentId: 'c-1',
      createdAt: DateTime(2026, 1, 2),
    );

    final c3 = CommitSummaryItem(
      id: 'c-3',
      hash: 'h-3',
      message: 'Experiment tweak',
      headline: 'Experiment tweak',
      parentId: 'c-1',
      createdAt: DateTime(2026, 1, 3),
    );

    final mainBranch = const BranchView(
      name: 'main',
      isDefault: true,
      laneIndex: 0,
      headCommitId: 'c-2',
    );

    final expBranch = const BranchView(
      name: 'exp/tweak',
      isDefault: false,
      laneIndex: 1,
      headCommitId: 'c-3',
    );

    setUp(() {
      mockCommitsRepo = MockCommitsRepository();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test(
      'initial build loads history, computes layout, and sets selectedCommitHash',
      () async {
        when(
          () => mockCommitsRepo.getRecipeHistory(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            branch: any(named: 'branch'),
            cursor: any(named: 'cursor'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => Ok(
            CommitHistoryPage(
              commits: [c2, c1],
              branches: [mainBranch],
              hasMore: false,
            ),
          ),
        );

        final container = createContainer();
        final state = await container.read(
          recipeHistoryControllerProvider('oscar', 'carbonara').future,
        );

        expect(state.commits.length, equals(2));
        expect(state.layouts.length, equals(2));
        expect(state.selectedCommitHash, equals('h-2'));
        expect(state.firstParentOnly, isFalse);
      },
    );

    test('selectCommit updates selectedCommitHash', () async {
      when(
        () => mockCommitsRepo.getRecipeHistory(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          branch: any(named: 'branch'),
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CommitHistoryPage(
            commits: [c2, c1],
            branches: [mainBranch],
            hasMore: false,
          ),
        ),
      );

      final container = createContainer();
      await container.read(
        recipeHistoryControllerProvider('oscar', 'carbonara').future,
      );

      final notifier = container.read(
        recipeHistoryControllerProvider('oscar', 'carbonara').notifier,
      );
      notifier.selectCommit('h-1');

      final updatedState = container
          .read(recipeHistoryControllerProvider('oscar', 'carbonara'))
          .value!;
      expect(updatedState.selectedCommitHash, equals('h-1'));
    });

    test('filterByBranch reloads history with specified branch', () async {
      when(
        () => mockCommitsRepo.getRecipeHistory(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          branch: null,
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CommitHistoryPage(
            commits: [c3, c2, c1],
            branches: [mainBranch, expBranch],
            hasMore: false,
          ),
        ),
      );

      when(
        () => mockCommitsRepo.getRecipeHistory(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          branch: 'exp/tweak',
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CommitHistoryPage(
            commits: [c3, c1],
            branches: [mainBranch, expBranch],
            hasMore: false,
          ),
        ),
      );

      final container = createContainer();
      await container.read(
        recipeHistoryControllerProvider('oscar', 'carbonara').future,
      );

      final notifier = container.read(
        recipeHistoryControllerProvider('oscar', 'carbonara').notifier,
      );
      await notifier.filterByBranch('exp/tweak');

      final state = container
          .read(recipeHistoryControllerProvider('oscar', 'carbonara'))
          .value!;
      expect(state.activeBranch, equals('exp/tweak'));
      expect(state.commits.length, equals(2));
    });

    test(
      'toggleFirstParentOnly filters history linearly along parentId chain',
      () async {
        when(
          () => mockCommitsRepo.getRecipeHistory(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            branch: any(named: 'branch'),
            cursor: any(named: 'cursor'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => Ok(
            CommitHistoryPage(
              commits: [c3, c2, c1],
              branches: [mainBranch, expBranch],
              hasMore: false,
            ),
          ),
        );

        final container = createContainer();
        await container.read(
          recipeHistoryControllerProvider('oscar', 'carbonara').future,
        );

        final notifier = container.read(
          recipeHistoryControllerProvider('oscar', 'carbonara').notifier,
        );
        await notifier.toggleFirstParentOnly();

        final state = container
            .read(recipeHistoryControllerProvider('oscar', 'carbonara'))
            .value!;
        expect(state.firstParentOnly, isTrue);
        // Main branch head is c2 -> parent c1
        expect(state.commits.map((c) => c.id).toList(), equals(['c-2', 'c-1']));
      },
    );
  });
}
