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

  setUpAll(() {
    registerFallbackValue(UpdateAvatarRequest(mediaId: 'med-fallback'));
  });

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

    test('maps avatar MediaRef onto ChefProfile', () async {
      final avatar = MediaRef(
        mediaId: 'med-avatar',
        sha256: 'hash',
        width: 256,
        height: 256,
        altText: 'Oscar avatar',
        url: 'https://cdn.example.com/avatar.webp',
        expiresAt: now,
      );
      final userProfile = UserProfileResponse(
        id: 'usr-1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.com',
        avatar: avatar,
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

      final profile = (result as Ok<ChefProfile, AppFailure>).value;
      expect(profile.avatar?.mediaId, equals('med-avatar'));
      expect(profile.avatar?.url, equals(avatar.url));
    });
  });

  group('ProfileRepository.getPublicProfile', () {
    test('returns Ok with public ChefProfile', () async {
      final publicProfile = PublicUserProfileResponse(
        id: 'usr-2',
        handle: 'chef_mario',
        displayName: 'Mario',
        avatar: MediaRef(
          mediaId: 'med-mario',
          url: 'https://cdn.example.com/mario.webp',
        ),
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
      expect(profile.avatar?.mediaId, equals('med-mario'));
    });
  });

  group('ProfileRepository.listMyRecipes', () {
    test('returns Ok with CursorPage of RecipeSummary', () async {
      final summary = RecipeSummaryResponse(
        id: 'rec-1',
        ownerId: 'usr-1',
        ownerHandle: 'oscar',
        ownerAvatar: MediaRef(mediaId: 'med-owner'),
        name: 'Pasta',
        slug: 'pasta',
        visibility: RecipeVisibility.PUBLIC,
        defaultBranchId: 'br-1',
        coverPhoto: MediaRef(mediaId: 'med-cover'),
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
      expect(p.items.first.ownerAvatar?.mediaId, equals('med-owner'));
      expect(p.items.first.coverPhoto?.mediaId, equals('med-cover'));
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

  group('ProfileRepository avatar mutations', () {
    test(
      'updateAvatar calls IdentityApi.updateCurrentUserAvatar and maps avatar',
      () async {
        final updatedProfile = UserProfileResponse(
          id: 'usr-1',
          handle: 'oscar',
          displayName: 'Oscar',
          email: 'oscar@gastrogit.com',
          avatar: MediaRef(
            mediaId: 'med-new-avatar',
            url: 'https://cdn.example.com/new-avatar.webp',
          ),
          createdAt: now,
        );

        when(
          () => mockIdentityApi.updateCurrentUserAvatar(
            updateAvatarRequest: any(named: 'updateAvatarRequest'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: updatedProfile,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/api/v1/users/me/avatar'),
          ),
        );

        final result = await repository.updateAvatar('med-new-avatar');

        expect(result.isOk, isTrue);
        final profile = (result as Ok<ChefProfile, AppFailure>).value;
        expect(profile.avatar?.mediaId, equals('med-new-avatar'));
        expect(
          profile.avatar?.url,
          equals('https://cdn.example.com/new-avatar.webp'),
        );

        final captured =
            verify(
                  () => mockIdentityApi.updateCurrentUserAvatar(
                    updateAvatarRequest: captureAny(
                      named: 'updateAvatarRequest',
                    ),
                  ),
                ).captured.single
                as UpdateAvatarRequest;
        expect(captured.mediaId, equals('med-new-avatar'));
      },
    );

    test(
      'removeAvatar calls IdentityApi.deleteCurrentUserAvatar and returns Ok',
      () async {
        when(() => mockIdentityApi.deleteCurrentUserAvatar()).thenAnswer(
          (_) async => Response<void>(
            statusCode: 204,
            requestOptions: RequestOptions(path: '/api/v1/users/me/avatar'),
          ),
        );

        final result = await repository.removeAvatar();

        expect(result.isOk, isTrue);
        verify(() => mockIdentityApi.deleteCurrentUserAvatar()).called(1);
      },
    );
  });
}
