import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({
    this.myProfileResult,
    this.publicProfileResult,
  });

  Result<ChefProfile, AppFailure>? myProfileResult;
  Result<ChefProfile, AppFailure>? publicProfileResult;

  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async {
    return myProfileResult ??
        Ok(
          ChefProfile(
            id: 'u1',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            createdAt: DateTime(2026, 1, 15),
          ),
        );
  }

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(String handle) async {
    return publicProfileResult ??
        Ok(
          ChefProfile(
            id: 'u2',
            handle: handle,
            displayName: 'Chef $handle',
            createdAt: DateTime(2026, 2, 20),
          ),
        );
  }
}

class _FakeRecipesRepository implements RecipesRepository {
  _FakeRecipesRepository({
    this.myRecipesResult,
    this.userRecipesResult,
  });

  Result<CursorPage<RecipeSummary>, AppFailure>? myRecipesResult;
  Result<CursorPage<RecipeSummary>, AppFailure>? userRecipesResult;
  String? lastCursorPassed;

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    lastCursorPassed = cursor;
    return myRecipesResult ??
        Ok(
          CursorPage(
            items: [
              RecipeSummary(
                id: 'r1',
                ownerId: 'u1',
                ownerHandle: 'oscar',
                name: 'Carbonara',
                slug: 'carbonara',
                isPublic: true,
                createdAt: DateTime(2026, 3, 1),
              ),
              RecipeSummary(
                id: 'r2',
                ownerId: 'u1',
                ownerHandle: 'oscar',
                name: 'Secret Sauce',
                slug: 'secret-sauce',
                isPublic: false,
                createdAt: DateTime(2026, 3, 2),
              ),
            ],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    lastCursorPassed = cursor;
    return userRecipesResult ??
        Ok(
          CursorPage(
            items: [
              RecipeSummary(
                id: 'r3',
                ownerId: 'u2',
                ownerHandle: ownerHandle,
                name: 'Public Dish',
                slug: 'public-dish',
                isPublic: true,
                createdAt: DateTime(2026, 3, 5),
              ),
            ],
            nextCursor: null,
            hasMore: false,
          ),
        );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('ChefProfileController', () {
    test('build(null) loads authenticated chef profile and own recipes', () async {
      final fakeProfileRepo = _FakeProfileRepository();
      final fakeRecipesRepo = _FakeRecipesRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(chefProfileControllerProvider(null).future);

      expect(state.profile.handle, 'oscar');
      expect(state.profile.displayName, 'Oscar');
      expect(state.recipes.length, 2);
      expect(state.allCount, 2);
      expect(state.publicCount, 1);
      expect(state.privateCount, 1);
      expect(state.hasMore, true);
      expect(state.nextCursor, 'cursor_2');
    });

    test('build("mario") loads public chef profile and public recipes', () async {
      final fakeProfileRepo = _FakeProfileRepository();
      final fakeRecipesRepo = _FakeRecipesRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(chefProfileControllerProvider('mario').future);

      expect(state.profile.handle, 'mario');
      expect(state.profile.displayName, 'Chef mario');
      expect(state.recipes.length, 1);
      expect(state.recipes.first.name, 'Public Dish');
      expect(state.hasMore, false);
    });

    test('setFilter updates recipe visibility filtering', () async {
      final fakeProfileRepo = _FakeProfileRepository();
      final fakeRecipesRepo = _FakeRecipesRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(chefProfileControllerProvider(null).future);

      container.read(chefProfileControllerProvider(null).notifier).setFilter(RecipeVisibilityFilter.publicOnly);
      expect(container.read(chefProfileControllerProvider(null)).value!.filteredRecipes.length, 1);
      expect(container.read(chefProfileControllerProvider(null)).value!.filteredRecipes.first.isPublic, isTrue);

      container.read(chefProfileControllerProvider(null).notifier).setFilter(RecipeVisibilityFilter.privateOnly);
      expect(container.read(chefProfileControllerProvider(null)).value!.filteredRecipes.length, 1);
      expect(container.read(chefProfileControllerProvider(null)).value!.filteredRecipes.first.isPublic, isFalse);
    });

    test('loadNextPage appends recipes using cursor pagination', () async {
      final fakeProfileRepo = _FakeProfileRepository();
      final fakeRecipesRepo = _FakeRecipesRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(chefProfileControllerProvider(null).future);

      fakeRecipesRepo.myRecipesResult = Ok(
        CursorPage(
          items: [
            RecipeSummary(
              id: 'r4',
              ownerId: 'u1',
              ownerHandle: 'oscar',
              name: 'Next Dish',
              slug: 'next-dish',
              isPublic: true,
              createdAt: DateTime(2026, 3, 10),
            ),
          ],
          nextCursor: null,
          hasMore: false,
        ),
      );

      await container.read(chefProfileControllerProvider(null).notifier).loadNextPage();

      final state = container.read(chefProfileControllerProvider(null)).value!;
      expect(state.recipes.length, 3);
      expect(state.hasMore, false);
      expect(fakeRecipesRepo.lastCursorPassed, 'cursor_2');
    });

    test('propagates NotFoundFailure when chef is not found', () async {
      final fakeProfileRepo = _FakeProfileRepository(
        publicProfileResult: const Err(NotFoundFailure('User not found')),
      );
      final fakeRecipesRepo = _FakeRecipesRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        ],
      );
      addTearDown(container.dispose);

      expect(
        () => container.read(chefProfileControllerProvider('unknown').future),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
