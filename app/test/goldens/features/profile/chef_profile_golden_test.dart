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
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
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

final _goldenChef = ChefProfile(
  id: 'u-gold-1',
  handle: 'oscar',
  displayName: 'Oscar',
  email: 'oscar@gastrogit.com',
  createdAt: DateTime.utc(2026, 1, 15),
);

final _goldenChef2 = ChefProfile(
  id: 'u-gold-2',
  handle: 'mario',
  displayName: 'Chef Mario',
  email: 'mario@gastrogit.com',
  createdAt: DateTime.utc(2026, 2, 20),
);

final _goldenRecipes = [
  RecipeSummary(
    id: 'r-gold-1',
    ownerId: 'u-gold-1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
    isPublic: true,
    createdAt: DateTime.utc(2026, 2, 1),
  ),
  RecipeSummary(
    id: 'r-gold-2',
    ownerId: 'u-gold-1',
    ownerHandle: 'oscar',
    name: 'Cacio e Pepe Secreto',
    slug: 'cacio-e-pepe-secreto',
    description: 'Pimienta tostada y emulsión cremosa de queso pecorino.',
    isPublic: false,
    createdAt: DateTime.utc(2026, 2, 2),
  ),
];

class _GoldenProfileRepository implements ProfileRepository {
  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async =>
      Ok(_goldenChef);

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async {
    if (handle == 'oscar') return Ok(_goldenChef);
    return Ok(_goldenChef2);
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(items: _goldenRecipes, nextCursor: null, hasMore: false),
    );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    if (ownerHandle == 'mario') {
      return const Ok(
        CursorPage<RecipeSummary>(items: [], nextCursor: null, hasMore: false),
      );
    }
    return Ok(
      CursorPage(
        items: _goldenRecipes.where((r) => r.isPublic).toList(),
        nextCursor: null,
        hasMore: false,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GoldenRecipesRepository implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listMyRecipes) {
      return Future.value(
        Ok<CursorPage<RecipeSummary>, AppFailure>(
          CursorPage(items: _goldenRecipes, nextCursor: null, hasMore: false),
        ),
      );
    }
    if (invocation.memberName == #listUserRecipes) {
      final owner = invocation.namedArguments[#ownerHandle] as String?;
      if (owner == 'mario') {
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
      return Future.value(
        Ok<CursorPage<RecipeSummary>, AppFailure>(
          CursorPage(
            items: _goldenRecipes.where((r) => r.isPublic).toList(),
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
  setUpAll(() {
    Logger.root.level = Level.OFF;
  });

  group('Chef Profile Screens Goldens', () {
    final testChef = AuthenticatedUser(
      id: 'u-gold-1',
      handle: 'oscar',
      displayName: 'Oscar',
      createdAt: DateTime.utc(2026, 1, 15),
    );

    gastroGoldenGroup(
      'Chef Profile Screens',
      fileName: 'chef_profile_screens',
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
        profileRepositoryProvider.overrideWithValue(_GoldenProfileRepository()),
        recipesRepositoryProvider.overrideWithValue(_GoldenRecipesRepository()),
      ],
      [
        const GoldenScenario(
          name: 'Profile Screen (Authenticated)',
          child: SizedBox(width: 400, height: 750, child: ProfileScreen()),
        ),
        GoldenScenario(
          name: 'Profile Screen (Guest)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => _GoldenAuthController(const AuthState.guest()),
                ),
              ],
              child: const ProfileScreen(),
            ),
          ),
        ),
        const GoldenScenario(
          name: 'Public Chef Profile Screen (Populated)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: PublicChefProfileScreen(handle: 'oscar'),
          ),
        ),
        const GoldenScenario(
          name: 'Public Chef Profile Screen (Empty)',
          child: SizedBox(
            width: 400,
            height: 750,
            child: PublicChefProfileScreen(handle: 'mario'),
          ),
        ),
      ],
    );
  });
}
