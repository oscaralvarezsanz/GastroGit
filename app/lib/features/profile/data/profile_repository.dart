import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository.g.dart';

/// Repository wrapping contract-first User Profile operations (ADR-014, ADR-018 §3).
class ProfileRepository {
  ProfileRepository({required IdentityApi identityApi})
    : _identityApi = identityApi;

  final IdentityApi _identityApi;

  /// Fetches the profile of the currently authenticated chef.
  Future<Result<ChefProfile, AppFailure>> getMyProfile() {
    return guardApiCall(() async {
      final response = await _identityApi.getCurrentUser();
      final data = response.data!;
      return ChefProfile(
        id: data.id,
        handle: data.handle,
        displayName: data.displayName.isNotEmpty ? data.displayName : null,
        email: data.email,
        createdAt: data.createdAt,
      );
    });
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
        createdAt: data.createdAt,
      );
    });
  }
}

/// Provides the singleton [ProfileRepository] instance.
@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return ProfileRepository(identityApi: api.getIdentityApi());
}
