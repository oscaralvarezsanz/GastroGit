import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

import '../../fixtures/carbonara_fixtures.dart';

final _sampleSummary = RecipeSummary(
  id: 'rec-1',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Auténtica carbonara romana con guanciale crujiente y pecorino romano.',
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
  rawMessage: 'feat: add guanciale and calibrate pecorino balance\n\nGuanciale renders richer fat; pecorino crust is superior.',
  headline: 'feat: add guanciale and calibrate pecorino balance',
  tastingNote: 'Guanciale renders richer fat; pecorino crust is superior.',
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

class _TestAuthController extends AuthController {
  _TestAuthController(this._state);
  final AuthState _state;

  @override
  AuthState build() => _state;
}

@widgetbook.UseCase(
  name: 'RecipeDetailScreen',
  type: RecipeDetailScreen,
  path: '[Features]/Recipes',
)
Widget recipeDetailScreenUseCase(BuildContext context) {
  final isOwner = context.knobs.boolean(
    label: 'Is Owner',
    initialValue: true,
  );

  final authState = isOwner
      ? AuthState.authenticated(
          user: AuthenticatedUser(
            id: 'u1',
            handle: 'oscar',
            createdAt: DateTime(2026),
          ),
        )
      : const AuthState.guest();

  return ProviderScope(
    overrides: [
      recipesRepositoryProvider.overrideWithValue(_FakeRecipesRepo()),
      branchesRepositoryProvider.overrideWithValue(_FakeBranchesRepo()),
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepo()),
      authControllerProvider.overrideWith(() => _TestAuthController(authState)),
    ],
    child: const RecipeDetailScreen(
      owner: 'oscar',
      slug: 'carbonara-clasica',
    ),
  );
}

@widgetbook.UseCase(
  name: 'CommitDetailScreen',
  type: CommitDetailScreen,
  path: '[Features]/Recipes',
)
Widget commitDetailScreenUseCase(BuildContext context) {
  return ProviderScope(
    overrides: [
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepo()),
    ],
    child: const CommitDetailScreen(
      owner: 'oscar',
      slug: 'carbonara-clasica',
      hash: 'a3f8a80',
    ),
  );
}
