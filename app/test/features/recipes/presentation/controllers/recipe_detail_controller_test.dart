import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/recipe_detail_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockRecipesRepository extends Mock implements RecipesRepository {}

class MockBranchesRepository extends Mock implements BranchesRepository {}

class MockCommitsRepository extends Mock implements CommitsRepository {}

void main() {
  group('RecipeDetailController', () {
    late MockRecipesRepository mockRecipesRepo;
    late MockBranchesRepository mockBranchesRepo;
    late MockCommitsRepository mockCommitsRepo;

    final sampleSummary = RecipeSummary(
      id: 'rec-1',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Carbonara Clásica',
      slug: 'carbonara-clasica',
      description: 'Classic recipe',
      isPublic: true,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    final headCommitView = CommitView(
      hash: 'a1b2c3d',
      message: 'feat: add guanciale',
      authorHandle: 'oscar',
      createdAt: DateTime.utc(2026, 10, 20),
    );

    final recipeDetail = RecipeDetail(
      summary: sampleSummary,
      defaultBranchName: 'main',
      headCommit: headCommitView,
    );

    const mainBranch = BranchView(
      name: 'main',
      isDefault: false,
      headCommitId: 'c1',
    );

    const expBranch = BranchView(
      name: 'exp/more-pepper',
      isDefault: false,
      headCommitId: 'c2',
    );

    const snapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'spaghetti',
          name: 'Spaghetti',
          quantity: QuantityView(amount: 320, unitCode: 'g'),
          anchor: true,
        ),
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 150, unitCode: 'g'),
        ),
      ],
      steps: [StepView(id: 's1', number: 1, instruction: 'Crisp @guanciale')],
      metadata: CookingMetadataView(servings: 4, difficulty: 'medium'),
    );

    final commitDetail = CommitDetail(
      id: 'c1',
      recipeId: 'rec-1',
      authorId: 'u1',
      hash: 'a1b2c3d',
      rawMessage: 'feat: add guanciale',
      headline: 'Add guanciale',
      snapshot: snapshot,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    setUp(() {
      mockRecipesRepo = MockRecipesRepository();
      mockBranchesRepo = MockBranchesRepository();
      mockCommitsRepo = MockCommitsRepository();

      when(
        () => mockRecipesRepo.getRecipe(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer((_) async => Ok(recipeDetail));

      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer((_) async => const Ok([mainBranch, expBranch]));

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: 'a1b2c3d',
        ),
      ).thenAnswer((_) async => Ok(commitDetail));
    });

    test(
      'build loads recipe, default branch, head commit, and sets initial scaling',
      () async {
        final container = ProviderContainer(
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(
          recipeDetailControllerProvider('oscar', 'carbonara-clasica').future,
        );

        expect(state.recipe.summary.name, 'Carbonara Clásica');
        expect(state.activeBranch.name, 'main');
        expect(state.headCommit.hash, 'a1b2c3d');
        expect(state.multiplier, 1.0);
        expect(state.servings, 4);
        expect(state.isBakersPercentageActive, isFalse);
        expect(state.hasMassAnchor, isTrue);
      },
    );

    test(
      'scaling and bakers percentage updates local state correctly',
      () async {
        final container = ProviderContainer(
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(
          recipeDetailControllerProvider('oscar', 'carbonara-clasica').notifier,
        );
        await container.read(
          recipeDetailControllerProvider('oscar', 'carbonara-clasica').future,
        );

        controller.setMultiplier(2.0);
        var state = container
            .read(recipeDetailControllerProvider('oscar', 'carbonara-clasica'))
            .value!;
        expect(state.multiplier, 2.0);
        expect(state.servings, 8);
        expect(state.scaledSnapshot.ingredients.first.quantity.amount, 640.0);

        controller.toggleBakersPercentage();
        state = container
            .read(recipeDetailControllerProvider('oscar', 'carbonara-clasica'))
            .value!;
        expect(state.isBakersPercentageActive, isTrue);
        expect(state.bakersPercentages['spaghetti'], 100.0);
        expect(state.bakersPercentages['guanciale'], 46.88);

        controller.resetScaling();
        state = container
            .read(recipeDetailControllerProvider('oscar', 'carbonara-clasica'))
            .value!;
        expect(state.multiplier, 1.0);
        expect(state.servings, 4);
      },
    );

    test(
      'switchBranch loads target branch head commit using headCommitId rather than branch name',
      () async {
        final expCommitDetail = CommitDetail(
          id: 'c2',
          recipeId: 'rec-1',
          authorId: 'u1',
          hash: 'e9f8a7b',
          rawMessage: 'feat: add more pepper',
          headline: 'Add more pepper',
          snapshot: snapshot,
          createdAt: DateTime.utc(2026, 10, 21),
        );

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'c2',
          ),
        ).thenAnswer((_) async => Ok(expCommitDetail));

        final container = ProviderContainer(
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(
          recipeDetailControllerProvider('oscar', 'carbonara-clasica').notifier,
        );
        await container.read(
          recipeDetailControllerProvider('oscar', 'carbonara-clasica').future,
        );

        await controller.switchBranch('exp/more-pepper');

        final state = container
            .read(recipeDetailControllerProvider('oscar', 'carbonara-clasica'))
            .value!;
        expect(state.activeBranch.name, 'exp/more-pepper');
        expect(state.headCommit.id, 'c2');
        verify(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'c2',
          ),
        ).called(1);
      },
    );
  });
}
