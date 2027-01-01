import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/core/network/media_ref_mapper.dart';
import 'package:gastrogit/core/network/recipe_summary_mapper.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository.g.dart';

/// Repository wrapping contract-first User Profile operations (ADR-014, ADR-018 §3).
class ProfileRepository {
  ProfileRepository({
    required IdentityApi identityApi,
    required RecipesApi recipesApi,
  }) : _identityApi = identityApi,
       _recipesApi = recipesApi;

  final IdentityApi _identityApi;
  final RecipesApi _recipesApi;

  /// Fetches the profile of the currently authenticated chef.
  Future<Result<ChefProfile, AppFailure>> getMyProfile() {
    return guardApiCall(() async {
      final response = await _identityApi.getCurrentUser();
      return _mapUserProfile(response.data!);
    });
  }

  /// Sets or replaces the authenticated chef's profile picture.
  Future<Result<ChefProfile, AppFailure>> updateAvatar(String mediaId) {
    return guardApiCall(() async {
      final response = await _identityApi.updateCurrentUserAvatar(
        updateAvatarRequest: UpdateAvatarRequest(mediaId: mediaId),
      );
      return _mapUserProfile(response.data!);
    });
  }

  /// Removes the authenticated chef's profile picture.
  Future<Result<void, AppFailure>> removeAvatar() {
    return guardApiCall(() async {
      await _identityApi.deleteCurrentUserAvatar();
    });
  }

  ChefProfile _mapUserProfile(UserProfileResponse data) {
    return ChefProfile(
      id: data.id,
      handle: data.handle,
      displayName: data.displayName.isNotEmpty ? data.displayName : null,
      email: data.email,
      avatar: data.avatar?.toDomain(),
      createdAt: data.createdAt,
    );
  }

  /// Fetches the public profile of a chef by [handle].
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(String handle) {
    return guardApiCall(() async {
      final response = await _identityApi.getUserByHandle(handle: handle);
      final data = response.data!;
      return ChefProfile(
        id: data.id,
        handle: data.handle,
        displayName: data.displayName.isNotEmpty ? data.displayName : null,
        email: null,
        avatar: data.avatar?.toDomain(),
        createdAt: data.createdAt,
      );
    });
  }

  /// Lists recipes owned by the currently authenticated chef.
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.listMyRecipes(
        cursor: cursor,
        limit: limit,
      );
      final data = response.data!;
      return CursorPage<RecipeSummary>(
        items: data.items.map((r) => r.toDomain()).toList(),
        nextCursor: data.nextCursor,
        hasMore: data.hasMore,
      );
    });
  }

  /// Lists recipes owned by a specific [ownerHandle].
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.listUserRecipes(
        ownerHandle: ownerHandle,
        cursor: cursor,
        limit: limit,
      );
      final data = response.data!;
      return CursorPage<RecipeSummary>(
        items: data.items.map((r) => r.toDomain()).toList(),
        nextCursor: data.nextCursor,
        hasMore: data.hasMore,
      );
    });
  }
}

/// Provides the singleton [ProfileRepository] instance.
@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return ProfileRepository(
    identityApi: api.getIdentityApi(),
    recipesApi: api.getRecipesApi(),
  );
}
