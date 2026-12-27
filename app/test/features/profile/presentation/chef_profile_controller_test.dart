import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/chef_profile_controller.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockMediaUploadService extends Mock implements MediaUploadService {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.publicProfileResult});

  Result<ChefProfile, AppFailure>? myProfileResult;
  Result<ChefProfile, AppFailure>? publicProfileResult;
  Result<CursorPage<RecipeSummary>, AppFailure>? myRecipesResult;
  Result<CursorPage<RecipeSummary>, AppFailure>? userRecipesResult;
  Result<ChefProfile, AppFailure>? updateAvatarResult;
  Result<void, AppFailure>? removeAvatarResult;
  String? lastCursorPassed;
  String? lastUpdatedAvatarMediaId;
  int removeAvatarCalls = 0;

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
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async {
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
  Future<Result<ChefProfile, AppFailure>> updateAvatar(String mediaId) async {
    lastUpdatedAvatarMediaId = mediaId;
    return updateAvatarResult ??
        Ok(
          ChefProfile(
            id: 'u1',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            avatar: MediaRefView(
              mediaId: mediaId,
              url: 'https://cdn.example.com/$mediaId.webp',
            ),
            createdAt: DateTime(2026, 1, 15),
          ),
        );
  }

  @override
  Future<Result<void, AppFailure>> removeAvatar() async {
    removeAvatarCalls += 1;
    return removeAvatarResult ?? const Ok<void, AppFailure>(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('ChefProfileController', () {
    test(
      'build(null) loads authenticated chef profile and own recipes',
      () async {
        final fakeProfileRepo = _FakeProfileRepository();

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(
          chefProfileControllerProvider(null).future,
        );

        expect(state.profile.handle, 'oscar');
        expect(state.profile.displayName, 'Oscar');
        expect(state.recipes.length, 2);
        expect(state.allCount, 2);
        expect(state.publicCount, 1);
        expect(state.privateCount, 1);
        expect(state.hasMore, true);
        expect(state.nextCursor, 'cursor_2');
      },
    );

    test(
      'build("mario") loads public chef profile and public recipes',
      () async {
        final fakeProfileRepo = _FakeProfileRepository();

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          ],
        );
        addTearDown(container.dispose);

        final state = await container.read(
          chefProfileControllerProvider('mario').future,
        );

        expect(state.profile.handle, 'mario');
        expect(state.profile.displayName, 'Chef mario');
        expect(state.recipes.length, 1);
        expect(state.recipes.first.name, 'Public Dish');
        expect(state.hasMore, false);
      },
    );

    test('setFilter updates recipe visibility filtering', () async {
      final fakeProfileRepo = _FakeProfileRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(chefProfileControllerProvider(null).future);

      container
          .read(chefProfileControllerProvider(null).notifier)
          .setFilter(RecipeVisibilityFilter.publicOnly);
      expect(
        container
            .read(chefProfileControllerProvider(null))
            .value!
            .filteredRecipes
            .length,
        1,
      );
      expect(
        container
            .read(chefProfileControllerProvider(null))
            .value!
            .filteredRecipes
            .first
            .isPublic,
        isTrue,
      );

      container
          .read(chefProfileControllerProvider(null).notifier)
          .setFilter(RecipeVisibilityFilter.privateOnly);
      expect(
        container
            .read(chefProfileControllerProvider(null))
            .value!
            .filteredRecipes
            .length,
        1,
      );
      expect(
        container
            .read(chefProfileControllerProvider(null))
            .value!
            .filteredRecipes
            .first
            .isPublic,
        isFalse,
      );
    });

    test('loadNextPage appends recipes using cursor pagination', () async {
      final fakeProfileRepo = _FakeProfileRepository();

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
        ],
      );
      addTearDown(container.dispose);

      await container.read(chefProfileControllerProvider(null).future);

      fakeProfileRepo.myRecipesResult = Ok(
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

      await container
          .read(chefProfileControllerProvider(null).notifier)
          .loadNextPage();

      final state = container.read(chefProfileControllerProvider(null)).value!;
      expect(state.recipes.length, 3);
      expect(state.hasMore, false);
      expect(fakeProfileRepo.lastCursorPassed, 'cursor_2');
    });

    test('propagates NotFoundFailure when chef is not found', () async {
      final fakeProfileRepo = _FakeProfileRepository(
        publicProfileResult: const Err(NotFoundFailure('User not found')),
      );

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
        ],
      );
      addTearDown(container.dispose);

      expect(
        () => container.read(chefProfileControllerProvider('unknown').future),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test(
      'uploadAvatar uploads bytes with avatar purpose and refreshes profile and AuthController',
      () async {
        final fakeProfileRepo = _FakeProfileRepository();
        final mockUpload = _MockMediaUploadService();
        final sourceBytes = Uint8List.fromList([1, 2, 3]);
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          email: 'oscar@gastrogit.com',
          createdAt: DateTime(2026, 1, 15),
        );

        when(
          () => mockUpload.uploadBytes(
            sourceBytes: sourceBytes,
            purpose: MediaPurposeType.avatar,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double)?;
          onProgress?.call(0.5);
          return const Ok(
            MediaUploadResult(
              mediaId: 'med-avatar-9',
              sha256: 'abc123',
              url: 'https://cdn.example.com/med-avatar-9.webp',
            ),
          );
        });

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
            mediaUploadServiceProvider.overrideWithValue(mockUpload),
            authControllerProvider.overrideWith(
              () => _FakeAuthController(AuthState.authenticated(user: user)),
            ),
          ],
        );
        addTearDown(container.dispose);

        await container.read(chefProfileControllerProvider(null).future);
        final res = await container
            .read(chefProfileControllerProvider(null).notifier)
            .uploadAvatar(sourceBytes);

        expect(res?.isOk, isTrue);
        expect(fakeProfileRepo.lastUpdatedAvatarMediaId, 'med-avatar-9');
        final state = container
            .read(chefProfileControllerProvider(null))
            .value!;
        expect(state.profile.avatar?.mediaId, 'med-avatar-9');
        expect(state.isUpdatingAvatar, isFalse);
        expect(state.avatarUploadProgress, isNull);

        final authState = container.read(authControllerProvider);
        expect(
          (authState as AuthAuthenticated).user.avatar?.mediaId,
          'med-avatar-9',
        );
      },
    );

    test(
      'uploadAvatar failure resets updating flag and keeps prior avatar',
      () async {
        final fakeProfileRepo = _FakeProfileRepository()
          ..myProfileResult = Ok(
            ChefProfile(
              id: 'u1',
              handle: 'oscar',
              displayName: 'Oscar',
              email: 'oscar@gastrogit.com',
              avatar: const MediaRefView(mediaId: 'old-avatar'),
              createdAt: DateTime(2026, 1, 15),
            ),
          );
        final mockUpload = _MockMediaUploadService();
        final sourceBytes = Uint8List.fromList([4, 5, 6]);

        when(
          () => mockUpload.uploadBytes(
            sourceBytes: sourceBytes,
            purpose: MediaPurposeType.avatar,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer(
          (_) async => const Err(MediaQuotaExceededFailure('Quota exceeded')),
        );

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
            mediaUploadServiceProvider.overrideWithValue(mockUpload),
          ],
        );
        addTearDown(container.dispose);

        await container.read(chefProfileControllerProvider(null).future);
        final res = await container
            .read(chefProfileControllerProvider(null).notifier)
            .uploadAvatar(sourceBytes);

        expect(res, isA<Err<ChefProfile, AppFailure>>());
        expect(fakeProfileRepo.lastUpdatedAvatarMediaId, isNull);
        final state = container
            .read(chefProfileControllerProvider(null))
            .value!;
        expect(state.profile.avatar?.mediaId, 'old-avatar');
        expect(state.isUpdatingAvatar, isFalse);
        expect(state.avatarUploadProgress, isNull);
      },
    );

    test(
      'uploadAvatar returns null and skips state updates when disposed mid-upload',
      () async {
        final fakeProfileRepo = _FakeProfileRepository();
        final mockUpload = _MockMediaUploadService();
        final sourceBytes = Uint8List.fromList([7, 8, 9]);
        final uploadCompleter =
            Completer<Result<MediaUploadResult, AppFailure>>();
        void Function(double)? capturedProgress;

        when(
          () => mockUpload.uploadBytes(
            sourceBytes: sourceBytes,
            purpose: MediaPurposeType.avatar,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) {
          capturedProgress =
              invocation.namedArguments[#onProgress] as void Function(double)?;
          return uploadCompleter.future;
        });

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
            mediaUploadServiceProvider.overrideWithValue(mockUpload),
          ],
        );

        await container.read(chefProfileControllerProvider(null).future);
        final controller = container.read(
          chefProfileControllerProvider(null).notifier,
        );

        final uploadFuture = controller.uploadAvatar(sourceBytes);
        capturedProgress?.call(0.25);
        expect(
          container
              .read(chefProfileControllerProvider(null))
              .value!
              .avatarUploadProgress,
          0.25,
        );

        container.dispose();
        capturedProgress?.call(0.75);
        uploadCompleter.complete(
          const Ok(
            MediaUploadResult(
              mediaId: 'med-disposed',
              sha256: 'deadbeef',
              url: 'https://cdn.example.com/med-disposed.webp',
            ),
          ),
        );

        final res = await uploadFuture;
        expect(res, isNull);
        expect(fakeProfileRepo.lastUpdatedAvatarMediaId, isNull);
      },
    );

    test(
      'uploadAvatar failure on profileRepository.updateAvatar resets updating flag and preserves prior avatar',
      () async {
        final fakeProfileRepo = _FakeProfileRepository()
          ..myProfileResult = Ok(
            ChefProfile(
              id: 'u1',
              handle: 'oscar',
              displayName: 'Oscar',
              email: 'oscar@gastrogit.com',
              avatar: const MediaRefView(mediaId: 'prior-avatar'),
              createdAt: DateTime(2026, 1, 15),
            ),
          )
          ..updateAvatarResult = const Err(
            UnknownFailure(status: 500, detail: 'Avatar update failed'),
          );
        final mockUpload = _MockMediaUploadService();
        final sourceBytes = Uint8List.fromList([10, 11, 12]);

        when(
          () => mockUpload.uploadBytes(
            sourceBytes: sourceBytes,
            purpose: MediaPurposeType.avatar,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double)?;
          onProgress?.call(1.0);
          return const Ok(
            MediaUploadResult(
              mediaId: 'med-uploaded-but-api-failed',
              sha256: 'abc',
              url: 'https://cdn.example.com/med.webp',
            ),
          );
        });

        final container = ProviderContainer(
          overrides: [
            profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
            mediaUploadServiceProvider.overrideWithValue(mockUpload),
          ],
        );
        addTearDown(container.dispose);

        await container.read(chefProfileControllerProvider(null).future);
        final res = await container
            .read(chefProfileControllerProvider(null).notifier)
            .uploadAvatar(sourceBytes);

        expect(res, isA<Err<ChefProfile, AppFailure>>());
        expect(
          fakeProfileRepo.lastUpdatedAvatarMediaId,
          'med-uploaded-but-api-failed',
        );
        final state = container
            .read(chefProfileControllerProvider(null))
            .value!;
        expect(state.profile.avatar?.mediaId, 'prior-avatar');
        expect(state.isUpdatingAvatar, isFalse);
        expect(state.avatarUploadProgress, isNull);
      },
    );

    test('removeAvatar clears avatar on profile and AuthController', () async {
      final existingAvatar = const MediaRefView(mediaId: 'med-existing');
      final fakeProfileRepo = _FakeProfileRepository()
        ..myProfileResult = Ok(
          ChefProfile(
            id: 'u1',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            avatar: existingAvatar,
            createdAt: DateTime(2026, 1, 15),
          ),
        );
      final user = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.com',
        avatar: existingAvatar,
        createdAt: DateTime(2026, 1, 15),
      );

      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(AuthState.authenticated(user: user)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(chefProfileControllerProvider(null).future);
      final res = await container
          .read(chefProfileControllerProvider(null).notifier)
          .removeAvatar();

      expect(res?.isOk, isTrue);
      expect(fakeProfileRepo.removeAvatarCalls, 1);
      final state = container.read(chefProfileControllerProvider(null)).value!;
      expect(state.profile.avatar, isNull);
      expect(state.isUpdatingAvatar, isFalse);

      final authState = container.read(authControllerProvider);
      expect((authState as AuthAuthenticated).user.avatar, isNull);
    });
  });
}
