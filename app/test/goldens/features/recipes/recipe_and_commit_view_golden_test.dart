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
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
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
  hash: 'a3f8a801234',
  message: 'refactor: switch bacon to cured guanciale',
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
  BranchView(name: 'exp/more-pepper', isDefault: false, laneIndex: 1),
];

const _rootSnapshot = RecipeSnapshotView(
  ingredients: [
    IngredientView(
      slug: 'spaghetti',
      name: 'Spaghetti',
      quantity: QuantityView(amount: 320, unitCode: 'g'),
      anchor: true,
    ),
    IngredientView(
      slug: 'bacon',
      name: 'Bacon',
      quantity: QuantityView(amount: 100, unitCode: 'g'),
    ),
  ],
  steps: [
    StepView(
      id: 'step-1',
      number: 1,
      instruction: 'Fry @bacon until crisp for [5 min]',
      durationSeconds: 300,
    ),
  ],
  metadata: CookingMetadataView(
    servings: 4,
    prepTimeMinutes: 10,
    cookTimeMinutes: 15,
    difficulty: 'easy',
  ),
);

final _rootCommit = CommitDetail(
  id: 'c1',
  recipeId: 'rec-1',
  authorId: 'u1',
  hash: 'c1a2b3d4567',
  rawMessage:
      'feat: initial carbonara draft\n\nFirst supermarket bacon attempt.',
  headline: 'feat: initial carbonara draft',
  tastingNote: 'First supermarket bacon attempt.',
  snapshot: _rootSnapshot,
  createdAt: DateTime.utc(2026, 10, 15),
);

const _childSnapshot = RecipeSnapshotView(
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
      preparation: 'cut into thick strips',
    ),
    IngredientView(
      slug: 'pecorino-romano',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 50, unitCode: 'g'),
      preparation: 'finely grated',
    ),
  ],
  steps: [
    StepView(
      id: 'step-1',
      number: 1,
      instruction: 'Crisp @guanciale in skillet for [8 min] at [160°C]',
      durationSeconds: 480,
      temperature: TemperatureView(degrees: 160, unit: TemperatureUnitView.c),
    ),
    StepView(
      id: 'step-2',
      number: 2,
      instruction: 'Boil @spaghetti in salted water for [10 min]',
      durationSeconds: 600,
    ),
  ],
  metadata: CookingMetadataView(
    servings: 4,
    prepTimeMinutes: 10,
    cookTimeMinutes: 18,
    difficulty: 'medium',
  ),
);

final _childCommit = CommitDetail(
  id: 'c2',
  recipeId: 'rec-1',
  authorId: 'u1',
  parentId: 'c1a2b3d4567',
  hash: 'a3f8a801234',
  rawMessage:
      'refactor: switch bacon to cured guanciale\n\nGuanciale fat emulsifies perfectly with pasta water.',
  headline: 'refactor: switch bacon to cured guanciale',
  tastingNote: 'Guanciale fat emulsifies perfectly with pasta water.',
  snapshot: _childSnapshot,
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
      final hash = invocation.namedArguments[#commitHash] as String?;
      if (hash == 'c1a2b3d4567') {
        return Future.value(Ok<CommitDetail, AppFailure>(_rootCommit));
      }
      return Future.value(Ok<CommitDetail, AppFailure>(_childCommit));
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  final testChef = AuthenticatedUser(
    id: 'u1',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 20),
  );

  group('Recipe and Commit Views Golden Tests', () {
    gastroGoldenGroup(
      'Recipe and Commit View Screens',
      fileName: 'recipe_and_commit_views',
      constraints: const BoxConstraints(),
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
      const [
        GoldenScenario(
          name: 'Recipe Detail Screen (Compact)',
          child: SizedBox(
            width: 400,
            height: 900,
            child: RecipeDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
          ),
        ),
        GoldenScenario(
          name: 'Commit Detail Screen (Diff & Snapshot)',
          child: SizedBox(
            width: 400,
            height: 900,
            child: CommitDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              hash: 'a3f8a801234',
            ),
          ),
        ),
        GoldenScenario(
          name: 'Recipe Detail Screen (Expanded 2-Col)',
          child: SizedBox(
            width: 1040,
            height: 800,
            child: RecipeDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
          ),
        ),
      ],
    );
  });
}
