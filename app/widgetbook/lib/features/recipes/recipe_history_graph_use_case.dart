import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

final _sampleBaseSnapshot = RecipeSnapshotView(
  ingredients: const [
    IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 100, unitCode: 'g'),
    ),
  ],
  steps: const [StepView(id: 's1', number: 1, instruction: 'Crisp guanciale')],
  metadata: const CookingMetadataView(servings: 2, difficulty: 'medium'),
);

final _sampleCommitDetail = CommitDetail(
  id: 'c-1',
  recipeId: 'rec-1',
  authorId: 'u1',
  hash: 'hash-c1',
  rawMessage: 'Authentic Carbonara',
  headline: 'Authentic Carbonara',
  snapshot: _sampleBaseSnapshot,
  createdAt: DateTime(2026, 1, 1),
);

class _FakeCommitsRepo implements CommitsRepository {
  _FakeCommitsRepo({required this.page});

  final CommitHistoryPage page;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecipeHistory) {
      return Future.value(Ok<CommitHistoryPage, AppFailure>(page));
    }
    if (invocation.memberName == #getCommit) {
      return Future.value(Ok<CommitDetail, AppFailure>(_sampleCommitDetail));
    }
    return super.noSuchMethod(invocation);
  }
}

@widgetbook.UseCase(
  name: 'Carbonara 3-Branch DAG',
  type: RecipeHistoryScreen,
  path: '[Features]/Recipes/History',
)
Widget recipeHistoryCarbonaraUseCase(BuildContext context) {
  final isOwner = context.knobs.boolean(label: 'Is Owner', initialValue: true);

  final authState = isOwner
      ? AuthState.authenticated(
          user: AuthenticatedUser(
            id: 'u1',
            handle: 'oscar',
            createdAt: DateTime(2026),
          ),
        )
      : const AuthState.guest();

  final c1 = CommitSummaryItem(
    id: 'c-1',
    hash: 'hash-c1',
    message: 'Authentic Carbonara',
    headline: 'Authentic Carbonara',
    authorHandle: 'oscar',
    createdAt: DateTime(2026, 1, 1),
  );
  final c2 = CommitSummaryItem(
    id: 'c-2',
    hash: 'hash-c2',
    message: 'Crisp guanciale gently — Why: Better texture',
    headline: 'Crisp guanciale gently',
    tastingNote: 'Better texture',
    authorHandle: 'oscar',
    parentId: 'c-1',
    createdAt: DateTime(2026, 1, 2),
  );
  final c3 = CommitSummaryItem(
    id: 'c-3',
    hash: 'hash-c3',
    message: 'More black pepper',
    headline: 'More black pepper',
    authorHandle: 'oscar',
    parentId: 'c-1',
    createdAt: DateTime(2026, 1, 3),
  );
  final c4 = CommitSummaryItem(
    id: 'c-4',
    hash: 'hash-c4',
    message: 'Blend Grana Padano 40%',
    headline: 'Blend Grana Padano 40%',
    authorHandle: 'oscar',
    parentId: 'c-2',
    createdAt: DateTime(2026, 1, 4),
  );

  final page = CommitHistoryPage(
    commits: [c4, c3, c2, c1],
    branches: const [
      BranchView(
        name: 'main',
        isDefault: true,
        laneIndex: 0,
        headCommitId: 'c-2',
      ),
      BranchView(
        name: 'exp/more-pepper',
        isDefault: false,
        laneIndex: 1,
        headCommitId: 'c-3',
      ),
      BranchView(
        name: 'exp/grana-padano-40',
        isDefault: false,
        laneIndex: 2,
        headCommitId: 'c-4',
      ),
    ],
    hasMore: false,
  );

  return ProviderScope(
    overrides: [
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepo(page: page)),
      authControllerProvider.overrideWith(() => _TestAuthController(authState)),
    ],
    child: const RecipeHistoryScreen(owner: 'oscar', slug: 'carbonara-clasica'),
  );
}

@widgetbook.UseCase(
  name: 'Diamond Merge DAG',
  type: RecipeHistoryScreen,
  path: '[Features]/Recipes/History',
)
Widget recipeHistoryDiamondMergeUseCase(BuildContext context) {
  final c1 = CommitSummaryItem(
    id: 'c-1',
    hash: 'hash-c1',
    message: 'Root Recipe',
    headline: 'Root Recipe',
    authorHandle: 'oscar',
    createdAt: DateTime(2026, 1, 1),
  );
  final c2 = CommitSummaryItem(
    id: 'c-2',
    hash: 'hash-c2',
    message: 'Main Line Tweak',
    headline: 'Main Line Tweak',
    authorHandle: 'oscar',
    parentId: 'c-1',
    createdAt: DateTime(2026, 1, 2),
  );
  final c3 = CommitSummaryItem(
    id: 'c-3',
    hash: 'hash-c3',
    message: 'Variant Branch Tweak',
    headline: 'Variant Branch Tweak',
    authorHandle: 'oscar',
    parentId: 'c-1',
    createdAt: DateTime(2026, 1, 3),
  );
  final c4 = CommitSummaryItem(
    id: 'c-4',
    hash: 'hash-c4',
    message: 'Merge Variant into Main',
    headline: 'Merge Variant into Main',
    authorHandle: 'oscar',
    parentId: 'c-2',
    mergeParentId: 'c-3',
    isMerge: true,
    createdAt: DateTime(2026, 1, 4),
  );

  final page = CommitHistoryPage(
    commits: [c4, c3, c2, c1],
    branches: const [
      BranchView(
        name: 'main',
        isDefault: true,
        laneIndex: 0,
        headCommitId: 'c-4',
      ),
      BranchView(
        name: 'exp/tweak',
        isDefault: false,
        laneIndex: 1,
        headCommitId: 'c-3',
      ),
    ],
    hasMore: false,
  );

  return ProviderScope(
    overrides: [
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepo(page: page)),
    ],
    child: const RecipeHistoryScreen(owner: 'oscar', slug: 'carbonara-clasica'),
  );
}
