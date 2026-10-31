@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_controller.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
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

final _goldenRecipe1 = RecipeSummary(
  id: 'rec-1',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
  isPublic: true,
  createdAt: DateTime.utc(2026, 10, 20),
);

final _goldenRecipe2 = RecipeSummary(
  id: 'rec-2',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Cacio e Pepe Secreto',
  slug: 'cacio-e-pepe-secreto',
  description: 'Pimienta tostada y emulsión cremosa de queso pecorino.',
  isPublic: false,
  createdAt: DateTime.utc(2026, 10, 21),
);

class _PopulatedExploreRepository implements ExploreRepository {
  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> exploreRecipes({
    String? query,
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(
        items: [_goldenRecipe1, _goldenRecipe2],
        nextCursor: null,
        hasMore: false,
      ),
    );
  }
}

class _EmptyExploreController extends ExploreController {
  @override
  Future<ExploreFeedState> build() async {
    return const ExploreFeedState(
      query: 'tacos',
      items: [],
      nextCursor: null,
      hasMore: false,
    );
  }
}

class _PopulatedRecipesRepository implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listMyRecipes) {
      return Future.value(
        Ok<CursorPage<RecipeSummary>, AppFailure>(
          CursorPage(
            items: [_goldenRecipe1, _goldenRecipe2],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

class _EmptyRecipesRepository implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listMyRecipes) {
      return Future.value(
        const Ok<CursorPage<RecipeSummary>, AppFailure>(
          CursorPage<RecipeSummary>(
            items: [],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  final testChef = AuthenticatedUser(
    id: 'user-goldens',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 20),
  );

  group('Explore and My Recipes Golden Tests', () {
    gastroGoldenGroup(
      'Explore and My Recipes Screens',
      fileName: 'explore_and_my_recipes_screens',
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
      ],
      [
        GoldenScenario(
          name: 'Explore Screen (Populated)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: ProviderScope(
              overrides: [
                exploreRepositoryProvider.overrideWithValue(
                  _PopulatedExploreRepository(),
                ),
              ],
              child: const ExploreScreen(),
            ),
          ),
        ),
        GoldenScenario(
          name: 'Explore Screen (Empty Search)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: ProviderScope(
              overrides: [
                exploreControllerProvider.overrideWith(
                  () => _EmptyExploreController(),
                ),
              ],
              child: const ExploreScreen(),
            ),
          ),
        ),
        GoldenScenario(
          name: 'My Recipes Screen (Populated with Badges)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: ProviderScope(
              overrides: [
                recipesRepositoryProvider.overrideWithValue(
                  _PopulatedRecipesRepository(),
                ),
              ],
              child: const MyRecipesScreen(),
            ),
          ),
        ),
        GoldenScenario(
          name: 'My Recipes Screen (Empty State)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: ProviderScope(
              overrides: [
                recipesRepositoryProvider.overrideWithValue(
                  _EmptyRecipesRepository(),
                ),
              ],
              child: const MyRecipesScreen(),
            ),
          ),
        ),
      ],
    );
  });
}
