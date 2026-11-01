@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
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
import 'package:logging/logging.dart';

import '../../../helpers/golden_scenarios.dart';

class _GoldenPreferencesController extends PreferencesController {
  @override
  AppPreferences build() => const AppPreferences(themeMode: ThemeMode.system);
}

class _GoldenAuthController extends AuthController {
  _GoldenAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

const _sampleBaseSnapshot = RecipeSnapshotView(
  ingredients: [
    IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 100, unitCode: 'g'),
    ),
  ],
  steps: [
    StepView(id: 's1', number: 1, instruction: 'Crisp guanciale in skillet'),
  ],
  metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
);

const _sampleModifiedSnapshot = RecipeSnapshotView(
  ingredients: [
    IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
    ),
  ],
  steps: [
    StepView(
      id: 's1',
      number: 1,
      instruction: 'Crisp guanciale gently in skillet',
    ),
  ],
  metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
);

final _sampleCommitDetailC1 = CommitDetail(
  id: 'c-1',
  recipeId: 'rec-1',
  authorId: 'u1',
  hash: 'hash-c1',
  rawMessage: 'Authentic Carbonara',
  headline: 'Authentic Carbonara',
  snapshot: _sampleBaseSnapshot,
  createdAt: DateTime.utc(2026, 1, 1),
);

final _sampleCommitDetailC2 = CommitDetail(
  id: 'c-2',
  recipeId: 'rec-1',
  authorId: 'u1',
  parentId: 'c-1',
  hash: 'hash-c2',
  rawMessage: 'Crisp guanciale to 150g — Why: Better fat rendering',
  headline: 'Crisp guanciale to 150g',
  tastingNote: 'Better fat rendering',
  snapshot: _sampleModifiedSnapshot,
  createdAt: DateTime.utc(2026, 1, 2),
);

final _c1 = CommitSummaryItem(
  id: 'c-1',
  hash: 'hash-c1',
  message: 'Authentic Carbonara',
  headline: 'Authentic Carbonara',
  authorHandle: 'oscar',
  createdAt: DateTime.utc(2026, 1, 1),
);

final _c2 = CommitSummaryItem(
  id: 'c-2',
  hash: 'hash-c2',
  message: 'Crisp guanciale to 150g — Why: Better fat rendering',
  headline: 'Crisp guanciale to 150g',
  tastingNote: 'Better fat rendering',
  authorHandle: 'oscar',
  parentId: 'c-1',
  createdAt: DateTime.utc(2026, 1, 2),
);

final _c3 = CommitSummaryItem(
  id: 'c-3',
  hash: 'hash-c3',
  message: 'More black pepper',
  headline: 'More black pepper',
  authorHandle: 'oscar',
  parentId: 'c-1',
  createdAt: DateTime.utc(2026, 1, 3),
);

final _c4 = CommitSummaryItem(
  id: 'c-4',
  hash: 'hash-c4',
  message: 'Blend Grana Padano 40%',
  headline: 'Blend Grana Padano 40%',
  authorHandle: 'oscar',
  parentId: 'c-2',
  createdAt: DateTime.utc(2026, 1, 4),
);

final _carbonaraHistoryPage = CommitHistoryPage(
  commits: [_c4, _c3, _c2, _c1],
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

class _GoldenCommitsRepo implements CommitsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecipeHistory) {
      return Future.value(
        Ok<CommitHistoryPage, AppFailure>(_carbonaraHistoryPage),
      );
    }
    if (invocation.memberName == #getCommit) {
      final hash = invocation.namedArguments[const Symbol('commitHash')];
      if (hash == 'hash-c1' || hash == 'c-1') {
        return Future.value(
          Ok<CommitDetail, AppFailure>(_sampleCommitDetailC1),
        );
      }
      return Future.value(Ok<CommitDetail, AppFailure>(_sampleCommitDetailC2));
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('Recipe History Graph Goldens', () {
    final testChef = AuthenticatedUser(
      id: 'u1',
      handle: 'oscar',
      email: 'oscar@gastrogit.com',
      createdAt: DateTime.utc(2026, 10, 20),
    );

    gastroGoldenGroup(
      'Recipe History Graph & Timeline Screen',
      fileName: 'recipe_history_screens',
      maxWidth: 1280.0,
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
        preferencesControllerProvider.overrideWith(
          () => _GoldenPreferencesController(),
        ),
        authControllerProvider.overrideWith(
          () => _GoldenAuthController(AuthState.authenticated(user: testChef)),
        ),
        commitsRepositoryProvider.overrideWithValue(_GoldenCommitsRepo()),
      ],
      [
        const GoldenScenario(
          name: 'Recipe History Graph (Compact)',
          child: SizedBox(
            width: 400,
            height: 850,
            child: RecipeHistoryScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
          ),
        ),
        const GoldenScenario(
          name: 'Recipe History Graph TwoPane (Expanded)',
          child: SizedBox(
            width: 1280,
            height: 800,
            child: RecipeHistoryScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
          ),
        ),
      ],
    );
  });
}
