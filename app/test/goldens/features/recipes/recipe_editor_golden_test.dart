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
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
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
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart';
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

final _sampleSummary = RecipeSummary(
  id: 'rec-1',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
  isPublic: true,
  createdAt: DateTime.utc(2026, 10, 20),
);

final _sampleHeadCommit = CommitView(
  hash: 'a3f8a80',
  message: 'feat: add guanciale and calibrate pecorino balance',
  authorHandle: 'oscar',
  createdAt: DateTime.utc(2026, 10, 20),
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

const _sampleSnapshot = RecipeSnapshotView(
  ingredients: [
    IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
      anchor: true,
      preparation: 'cut into thick matchsticks',
    ),
    IngredientView(
      slug: 'spaghetti',
      name: 'Spaghetti',
      quantity: QuantityView(amount: 400, unitCode: 'g'),
    ),
    IngredientView(
      slug: 'pecorino-romano',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 80, unitCode: 'g'),
      preparation: 'finely grated',
    ),
    IngredientView(
      slug: 'black-pepper',
      name: 'Black pepper',
      quantity: QuantityView(amount: 3, unitCode: 'g'),
      preparation: 'freshly cracked',
    ),
  ],
  steps: [
    StepView(
      id: 'step-1',
      number: 1,
      instruction:
          'Crisp @guanciale in a cold skillet over medium heat for [10 min].',
    ),
    StepView(
      id: 'step-2',
      number: 2,
      instruction: 'Boil @spaghetti until al dente.',
    ),
  ],
  metadata: CookingMetadataView(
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
  rawMessage: 'feat: initial snapshot',
  headline: 'feat: initial snapshot',
  snapshot: _sampleSnapshot,
  createdAt: DateTime.utc(2026, 10, 20),
);

class _GoldenRecipesRepo implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecipe) {
      return Future.value(Ok<RecipeDetail, AppFailure>(_sampleRecipeDetail));
    }
    return super.noSuchMethod(invocation);
  }
}

class _GoldenBranchesRepo implements BranchesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listBranches) {
      return Future.value(
        const Ok<List<BranchView>, AppFailure>(_sampleBranches),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

class _GoldenCommitsRepo implements CommitsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getCommit) {
      return Future.value(Ok<CommitDetail, AppFailure>(_sampleCommitDetail));
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('Recipe Editor & Composer Goldens', () {
    final testChef = AuthenticatedUser(
      id: 'u1',
      handle: 'oscar',
      email: 'oscar@gastrogit.com',
      createdAt: DateTime.utc(2026, 10, 20),
    );

    gastroGoldenGroup(
      'Recipe Editor Screen and Conflict Recovery',
      fileName: 'recipe_editor_screens',
      maxWidth: 1040.0,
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
        recipesRepositoryProvider.overrideWithValue(_GoldenRecipesRepo()),
        branchesRepositoryProvider.overrideWithValue(_GoldenBranchesRepo()),
        commitsRepositoryProvider.overrideWithValue(_GoldenCommitsRepo()),
      ],
      [
        const GoldenScenario(
          name: 'Recipe Editor - Create Mode (Compact)',
          child: SizedBox(
            width: 400,
            height: 900,
            child: RecipeEditorScreen(args: RecipeEditorArgs()),
          ),
        ),
        const GoldenScenario(
          name: 'Recipe Editor - Edit Mode (Expanded)',
          child: SizedBox(
            width: 1040,
            height: 850,
            child: RecipeEditorScreen(
              args: RecipeEditorArgs(
                owner: 'oscar',
                slug: 'carbonara-clasica',
                branch: 'main',
              ),
            ),
          ),
        ),
        GoldenScenario(
          name: 'NonFastForwardRecoverySheet (Compact Dialog)',
          child: SizedBox(
            width: 400,
            child: Material(
              color: Colors.transparent,
              child: NonFastForwardRecoverySheet(
                whatChanged: 'Dialed back black pepper',
                onSaveAsVariant: (_) {},
                onReviewLatest: () {},
              ),
            ),
          ),
        ),
      ],
    );
  });
}
