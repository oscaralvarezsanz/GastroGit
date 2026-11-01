import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockIdentityApi extends Mock implements IdentityApi {}

class MockRecipesApi extends Mock implements RecipesApi {}

void main() {
  late MockIdentityApi mockIdentityApi;
  late MockRecipesApi mockRecipesApi;
  late ProfileRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  setUp(() {
    mockIdentityApi = MockIdentityApi();
    mockRecipesApi = MockRecipesApi();
    repository = ProfileRepository(
      identityApi: mockIdentityApi,
      recipesApi: mockRecipesApi,
    );
  });

  group('ProfileRepository.getMyProfile', () {
    test('returns Ok with ChefProfile', () async {
      final userProfile = UserProfileResponse(
        id: 'usr-1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.com',
        createdAt: now,
      );

      when(() => mockIdentityApi.getCurrentUser()).thenAnswer(
        (_) async => Response(
          data: userProfile,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/auth/me'),
        ),
      );

      final result = await repository.getMyProfile();

      expect(result.isOk, isTrue);
      final profile = (result as Ok<ChefProfile, AppFailure>).value;
      expect(profile.handle, equals('oscar'));
      expect(profile.email, equals('oscar@gastrogit.com'));
    });
  });

  group('ProfileRepository.getPublicProfile', () {
    test('returns Ok with public ChefProfile', () async {
      final publicProfile = PublicUserProfileResponse(
        id: 'usr-2',
        handle: 'chef_mario',
        displayName: 'Mario',
        createdAt: now,
      );

      when(
        () => mockIdentityApi.getUserByHandle(handle: 'chef_mario'),
      ).thenAnswer(
        (_) async => Response(
          data: publicProfile,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/users/chef_mario'),
        ),
      );

      final result = await repository.getPublicProfile('chef_mario');

      expect(result.isOk, isTrue);
      final profile = (result as Ok<ChefProfile, AppFailure>).value;
      expect(profile.handle, equals('chef_mario'));
      expect(profile.email, isNull);
    });
  });

  group('ProfileRepository.listMyRecipes', () {
    test('returns Ok with CursorPage of RecipeSummary', () async {
      final summary = RecipeSummaryResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        name: 'Pasta',
        slug: 'pasta',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        createdAt: now,
      );
      final page = RecipePageResponse(items: [summary], hasMore: false);

      when(
        () => mockRecipesApi.listMyRecipes(cursor: null, limit: null),
      ).thenAnswer(
        (_) async => Response(
          data: page,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/recipes/mine'),
        ),
      );

      final result = await repository.listMyRecipes();

      expect(result.isOk, isTrue);
      final p = (result as Ok<CursorPage<RecipeSummary>, AppFailure>).value;
      expect(p.items, hasLength(1));
      expect(p.items.first.name, equals('Pasta'));
    });
  });

  group('ProfileRepository.listUserRecipes', () {
    test('returns Ok with CursorPage of RecipeSummary', () async {
      final summary = RecipeSummaryResponse(
        id: 'rec-2',
        ownerId: 'usr-2',
        ownerHandle: 'chef_mario',
        name: 'Pizza',
        slug: 'pizza',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-2',
        createdAt: now,
      );
      final page = RecipePageResponse(items: [summary], hasMore: false);

      when(
        () => mockRecipesApi.listUserRecipes(
          ownerHandle: 'chef_mario',
          cursor: null,
          limit: null,
        ),
      ).thenAnswer(
        (_) async => Response(
          data: page,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/users/chef_mario/recipes'),
        ),
      );

      final result = await repository.listUserRecipes(
        ownerHandle: 'chef_mario',
      );

      expect(result.isOk, isTrue);
      final p = (result as Ok<CursorPage<RecipeSummary>, AppFailure>).value;
      expect(p.items, hasLength(1));
      expect(p.items.first.name, equals('Pizza'));
    });
  });
}
