import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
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
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_controller.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

class _FakeRecipesRepo implements RecipesRepository {
  late RecipeDetail recipeDetail;

  @override
  Future<Result<RecipeDetail, AppFailure>> getRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return Ok(recipeDetail);
  }

  @override
  Future<Result<RecipeDetail, AppFailure>> createRecipe({
    CreateRecipeRequest? request,
    String? name,
    String? description,
    bool? isPublic,
    String? initialCommitMessage,
    RecipeSnapshotView? initialSnapshot,
  }) async {
    return Ok(recipeDetail);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBranchesRepo implements BranchesRepository {
  List<BranchView> branches = const [
    BranchView(name: 'main', isDefault: true, laneIndex: 0),
  ];
  String? createdBranchName;
  String? lastSourceCommitId;

  @override
  Future<Result<List<BranchView>, AppFailure>> listBranches({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return Ok(branches);
  }

  @override
  Future<Result<BranchView, AppFailure>> createBranch({
    required String ownerHandle,
    required String recipeSlug,
    CreateBranchRequest? request,
    String? branchName,
    String? sourceCommitId,
  }) async {
    createdBranchName = branchName ?? request?.name;
    lastSourceCommitId = sourceCommitId ?? request?.sourceCommitId;
    return Ok(
      BranchView(name: createdBranchName!, isDefault: false, laneIndex: 1),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCommitsRepo implements CommitsRepository {
  late CommitDetail commitDetail;
  bool shouldFailWithConflict = false;
  String? lastExpectedHeadId;
  String? lastBranchName;

  @override
  Future<Result<CommitDetail, AppFailure>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitHash,
  }) async {
    return Ok(commitDetail);
  }

  @override
  Future<Result<CommitDetail, AppFailure>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    CreateCommitRequest? request,
    String? expectedHeadCommitId,
    String? message,
    RecipeSnapshotView? snapshot,
    String? branchName,
  }) async {
    lastExpectedHeadId = expectedHeadCommitId ?? request?.expectedHeadCommitId;
    lastBranchName = branchName;
    if (shouldFailWithConflict) {
      return const Err(NonFastForwardFailure('Branch head has moved'));
    }
    return Ok(commitDetail);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('RecipeEditorController', () {
    const ing1 = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
      anchor: true,
    );

    const ing2 = IngredientView(
      slug: 'pecorino',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 50, unitCode: 'g'),
      anchor: false,
    );

    const step1 = StepView(
      id: 'step-1',
      number: 1,
      instruction: 'Cut @guanciale into strips.',
    );

    const step2 = StepView(
      id: 'step-2',
      number: 2,
      instruction: 'Grate @pecorino into egg yolks.',
    );

    const snapshot = RecipeSnapshotView(
      metadata: CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: 'medium',
      ),
      ingredients: [ing1, ing2],
      steps: [step1, step2],
    );

    final testCommit = CommitDetail(
      id: 'commit-1',
      recipeId: 'rec-1',
      authorId: 'user-1',
      hash: 'a1b2c3d4e5f6',
      rawMessage: 'Initial recipe',
      headline: 'Initial recipe',
      snapshot: snapshot,
      createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
    );

    final testRecipe = RecipeDetail(
      summary: RecipeSummary(
        id: 'rec-1',
        ownerId: 'user-1',
        ownerHandle: 'oscar',
        name: 'Classic Carbonara',
        slug: 'classic-carbonara',
        isPublic: true,
        defaultBranchId: 'b-1',
        createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
      ),
      defaultBranchName: 'main',
      headCommit: CommitView(
        hash: 'a1b2c3d4e5f6',
        message: 'Initial recipe',
        authorHandle: 'oscar',
        createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
      ),
    );

    late _FakeRecipesRepo fakeRecipesRepo;
    late _FakeBranchesRepo fakeBranchesRepo;
    late _FakeCommitsRepo fakeCommitsRepo;
    late ProviderContainer container;

    setUp(() {
      fakeRecipesRepo = _FakeRecipesRepo()..recipeDetail = testRecipe;
      fakeBranchesRepo = _FakeBranchesRepo();
      fakeCommitsRepo = _FakeCommitsRepo()..commitDetail = testCommit;

      container = ProviderContainer(
        overrides: [
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(fakeBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(fakeCommitsRepo),
        ],
      );
    });

    tearDown(() => container.dispose());

    test(
      'Create mode initializes with empty baseSnapshot and isCreateMode true',
      () async {
        const args = RecipeEditorArgs();
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );

        expect(state.isCreateMode, isTrue);
        expect(state.baseSnapshot, isNull);
        expect(state.draftSnapshot.ingredients, isNotEmpty);
        expect(state.draftSnapshot.steps, isNotEmpty);
      },
    );

    test(
      'Edit mode loads existing recipe snapshot and expectedHeadCommitId',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );

        expect(state.isCreateMode, isFalse);
        expect(state.baseSnapshot, snapshot);
        expect(state.draftSnapshot, snapshot);
        expect(state.expectedHeadCommitId, 'commit-1');
        expect(state.hasChanges, isFalse);
      },
    );

    test(
      'Toggling anchor on ingredient B clears anchor on ingredient A',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Make ingredient 2 the anchor
        notifier.updateIngredient(1, ing2.copyWith(anchor: true));

        final updatedState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(updatedState.draftSnapshot.ingredients[0].anchor, isFalse);
        expect(updatedState.draftSnapshot.ingredients[1].anchor, isTrue);
      },
    );

    test(
      'Reordering step 2 and step 1 preserves their StepIds while updating contiguous stepNumber',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Move index 1 (step-2) to index 0
        notifier.reorderSteps(1, 0);

        final updatedState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        final steps = updatedState.draftSnapshot.steps;

        expect(steps[0].id, 'step-2');
        expect(steps[0].number, 1);
        expect(steps[1].id, 'step-1');
        expect(steps[1].number, 2);
      },
    );

    test(
      'Handles 409 conflict: sets hasConflict and preserves draft edits and tasting note',
      () async {
        fakeCommitsRepo.shouldFailWithConflict = true;
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Make a change
        notifier.updateIngredient(
          0,
          ing1.copyWith(
            quantity: const QuantityView(amount: 200, unitCode: 'g'),
          ),
        );
        notifier.setWhatChanged('More guanciale');
        notifier.setTastingNote('Much richer flavor');

        final result = await notifier.submitCommit();
        expect(result.isErr, isTrue);

        final state = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(state.hasConflict, isTrue);
        expect(state.whatChanged, 'More guanciale');
        expect(state.tastingNote, 'Much richer flavor');
        expect(state.draftSnapshot.ingredients[0].quantity.amount, 200);
        expect(state.conflictSuggestedBranch, 'exp/more-guanciale');
      },
    );

    test(
      'saveAsNewVariant creates branch from originalExpectedHeadId and commits',
      () async {
        fakeCommitsRepo.shouldFailWithConflict = false;
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        notifier.setWhatChanged('More guanciale');
        final res = await notifier.saveAsNewVariant('exp/more-guanciale');

        expect(res.isOk, isTrue);
        expect(fakeBranchesRepo.createdBranchName, 'exp/more-guanciale');
        expect(fakeBranchesRepo.lastSourceCommitId, 'commit-1');
        expect(fakeCommitsRepo.lastBranchName, 'exp/more-guanciale');
        expect(fakeCommitsRepo.lastExpectedHeadId, 'commit-1');
      },
    );

    test(
      'Loading recipe for editing stores commit UUID in expectedHeadCommitId and submits it',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );
        expect(state.expectedHeadCommitId, 'commit-1');

        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );
        notifier.updateIngredient(
          0,
          ing1.copyWith(
            quantity: const QuantityView(amount: 200, unitCode: 'g'),
          ),
        );
        notifier.setWhatChanged('More guanciale');
        final res = await notifier.submitCommit();

        expect(res.isOk, isTrue);
        expect(fakeCommitsRepo.lastExpectedHeadId, 'commit-1');
      },
    );
  });
}
