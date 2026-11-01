import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/commit_detail_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockCommitsRepository extends Mock implements CommitsRepository {}

void main() {
  group('CommitDetailController', () {
    late MockCommitsRepository mockCommitsRepo;

    const parentSnapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 100, unitCode: 'g'),
        ),
      ],
      steps: [StepView(id: 's1', number: 1, instruction: 'Crisp guanciale')],
      metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
    );

    const childSnapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 150, unitCode: 'g'),
        ),
      ],
      steps: [StepView(id: 's1', number: 1, instruction: 'Crisp guanciale')],
      metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
    );

    final parentCommit = CommitDetail(
      id: 'c0',
      recipeId: 'rec-1',
      authorId: 'u1',
      hash: '0000000',
      rawMessage: 'initial commit',
      headline: 'Initial commit',
      snapshot: parentSnapshot,
      createdAt: DateTime.utc(2026, 10, 19),
    );

    final childCommit = CommitDetail(
      id: 'c1',
      recipeId: 'rec-1',
      authorId: 'u1',
      parentId: '0000000',
      hash: '1111111',
      rawMessage: 'feat: more guanciale',
      headline: 'More guanciale',
      snapshot: childSnapshot,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    setUp(() {
      mockCommitsRepo = MockCommitsRepository();

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: '1111111',
        ),
      ).thenAnswer((_) async => Ok(childCommit));

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: '0000000',
        ),
      ).thenAnswer((_) async => Ok(parentCommit));
    });

    test(
      'loads commit, parent commit, and computes diff when parentId is present',
      () async {
        final container = ProviderContainer(
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(
          commitDetailControllerProvider(
            'oscar',
            'carbonara-clasica',
            '1111111',
          ).future,
        );

        expect(state.commit.hash, '1111111');
        expect(state.parentCommit?.hash, '0000000');
        expect(state.diff, isNotNull);
        expect(state.diff!.ingredientShifts, hasLength(1));
      },
    );

    test(
      'omits parent commit and diff when parentId is null (root commit)',
      () async {
        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: '0000000',
          ),
        ).thenAnswer((_) async => Ok(parentCommit));

        final container = ProviderContainer(
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(
          commitDetailControllerProvider(
            'oscar',
            'carbonara-clasica',
            '0000000',
          ).future,
        );

        expect(state.commit.hash, '0000000');
        expect(state.parentCommit, isNull);
        expect(state.diff, isNull);
      },
    );
  });
}
