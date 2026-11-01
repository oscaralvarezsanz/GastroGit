import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '../../fixtures/carbonara_fixtures.dart';

final _sampleSummary = RecipeSummary(
  id: 'rec-1',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Auténtica carbonara romana con guanciale crujiente y pecorino.',
  isPublic: true,
  createdAt: DateTime(2026, 10, 20),
);

final _sampleHeadCommit = CommitView(
  hash: 'a3f8a80',
  message: 'feat: add guanciale and calibrate pecorino balance',
  authorHandle: 'oscar',
  createdAt: DateTime(2026, 10, 20),
);

final _sampleRecipeDetail = RecipeDetail(
  summary: _sampleSummary,
  defaultBranchName: 'main',
  headCommit: _sampleHeadCommit,
);

const _sampleBranches = [
  BranchView(name: 'main', isDefault: true, laneIndex: 0),
  BranchView(name: 'exp/crispy-guanciale', isDefault: false, laneIndex: 1),
];

final _sampleSnapshot = RecipeSnapshotView(
  ingredients: CarbonaraFixtures.ingredients,
  steps: CarbonaraFixtures.steps,
  metadata: const CookingMetadataView(
    servings: 4,
    prepTimeMinutes: 10,
    cookTimeMinutes: 15,
    difficulty: 'medium',
  ),
);

final _sampleCommitDetail = CommitDetail(
  id: 'c1',
  recipeId: 'rec-1',
  authorId: 'u1',
  hash: 'a3f8a80',
  rawMessage: 'feat: add guanciale and calibrate pecorino balance',
  headline: 'feat: add guanciale and calibrate pecorino balance',
  snapshot: _sampleSnapshot,
  createdAt: DateTime(2026, 10, 20),
);

class _FakeRecipesRepo implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecipe) {
      return Future.value(Ok(_sampleRecipeDetail));
    }
    return super.noSuchMethod(invocation);
  }
}

class _FakeBranchesRepo implements BranchesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listBranches) {
      return Future.value(const Ok(_sampleBranches));
    }
    return super.noSuchMethod(invocation);
  }
}

class _FakeCommitsRepo implements CommitsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getCommit) {
      return Future.value(Ok(_sampleCommitDetail));
    }
    return super.noSuchMethod(invocation);
  }
}

Widget _wrapWithOverrides(Widget child) {
  return ProviderScope(
    overrides: [
      recipesRepositoryProvider.overrideWithValue(_FakeRecipesRepo()),
      branchesRepositoryProvider.overrideWithValue(_FakeBranchesRepo()),
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepo()),
    ],
    child: child,
  );
}

@widgetbook.UseCase(
  name: 'Create Recipe Mode',
  type: RecipeEditorScreen,
  path: '[Features]/Recipes/Editor',
)
Widget recipeEditorCreateUseCase(BuildContext context) {
  return _wrapWithOverrides(
    const RecipeEditorScreen(args: RecipeEditorArgs()),
  );
}

@widgetbook.UseCase(
  name: 'Edit Iteration Mode',
  type: RecipeEditorScreen,
  path: '[Features]/Recipes/Editor',
)
Widget recipeEditorEditUseCase(BuildContext context) {
  return _wrapWithOverrides(
    const RecipeEditorScreen(
      args: RecipeEditorArgs(
        owner: 'oscar',
        slug: 'carbonara-clasica',
        branch: 'main',
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'Non-Fast-Forward Conflict Recovery',
  type: NonFastForwardRecoverySheet,
  path: '[Features]/Recipes/Editor',
)
Widget nonFastForwardRecoverySheetUseCase(BuildContext context) {
  return Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: NonFastForwardRecoverySheet(
          whatChanged: 'Dialed back black pepper',
          onSaveAsVariant: (_) {},
          onReviewLatest: () {},
        ),
      ),
    ),
  );
}
