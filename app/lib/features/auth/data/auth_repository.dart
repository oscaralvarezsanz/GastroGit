import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/core/network/media_ref_mapper.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/domain/handle_validator.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

/// Repository wrapping contract-first Identity API calls, TokenStorage, and cache management (ADR-014, ADR-018).
class AuthRepository {
  AuthRepository({
    required IdentityApi identityApi,
    required TokenStorage tokenStorage,
    required HttpCacheStore cacheStore,
    this.isWeb = kIsWeb,
  }) : _identityApi = identityApi,
       _tokenStorage = tokenStorage,
       _cacheStore = cacheStore;

  final IdentityApi _identityApi;
  final TokenStorage _tokenStorage;
  final HttpCacheStore _cacheStore;
  final bool isWeb;

  /// Restores session on app launch:
  /// - On mobile: verifies secure storage has refresh token, rotates it via `/auth/refresh`.
  /// - On web: attempts `/auth/refresh` once using the browser HttpOnly cookie.
  Future<AuthState> restoreSession() async {
    if (!isWeb) {
      final storedRefreshToken = await _tokenStorage.readRefreshToken();
      if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
        return const AuthState.guest();
      }

      try {
        final response = await _identityApi.refreshAccessToken(
          refreshRequest: RefreshRequest(refreshToken: storedRefreshToken),
        );
        final data = response.data;
        if (data == null) {
          await _tokenStorage.clear();
          return const AuthState.guest();
        }

        _tokenStorage.setAccessToken(data.accessToken);
        if (data.refreshToken != null && data.refreshToken!.isNotEmpty) {
          await _tokenStorage.writeRefreshToken(data.refreshToken);
        }

        return AuthState.authenticated(user: data.user.toDomain());
      } catch (_) {
        await _tokenStorage.clear();
        return const AuthState.guest();
      }
    } else {
      // Web platform strategy: send stored fallback refresh token if present,
      // otherwise attempt refresh relying on the browser HttpOnly cookie.
      try {
        final storedRefreshToken = await _tokenStorage.readRefreshToken();
        final response = await _identityApi.refreshAccessToken(
          refreshRequest:
              storedRefreshToken != null && storedRefreshToken.isNotEmpty
              ? RefreshRequest(refreshToken: storedRefreshToken)
              : null,
        );
        final data = response.data;
        if (data == null) {
          await _tokenStorage.clear();
          return const AuthState.guest();
        }

        _tokenStorage.setAccessToken(data.accessToken);
        if (data.refreshToken != null && data.refreshToken!.isNotEmpty) {
          await _tokenStorage.writeRefreshToken(data.refreshToken);
        }
        return AuthState.authenticated(user: data.user.toDomain());
      } catch (_) {
        await _tokenStorage.clear();
        return const AuthState.guest();
      }
    }
  }

  /// Signs in an existing chef using credentials.
  Future<AuthenticatedUser> signIn({
    required String handle,
    required String password,
  }) async {
    final response = await _identityApi.login(
      loginRequest: LoginRequest(
        handle: HandleValidator.normalize(handle),
        password: password,
      ),
    );

    final data = response.data!;
    _tokenStorage.setAccessToken(data.accessToken);

    if (data.refreshToken != null && data.refreshToken!.isNotEmpty) {
      await _tokenStorage.writeRefreshToken(data.refreshToken);
    }

    return data.user.toDomain();
  }

  /// Registers a new chef account.
  Future<AuthenticatedUser> signUp({
    required String handle,
    String? displayName,
    required String password,
  }) async {
    final response = await _identityApi.register(
      registerRequest: RegisterRequest(
        handle: HandleValidator.normalize(handle),
        displayName: displayName != null && displayName.trim().isNotEmpty
            ? displayName.trim()
            : null,
        password: password,
      ),
    );

    final data = response.data!;
    _tokenStorage.setAccessToken(data.accessToken);

    if (data.refreshToken != null && data.refreshToken!.isNotEmpty) {
      await _tokenStorage.writeRefreshToken(data.refreshToken);
    }

    return data.user.toDomain();
  }

  /// Revokes refresh token (best-effort) and clears local credentials and HTTP cache.
  Future<void> signOut() async {
    try {
      final storedRefreshToken = await _tokenStorage.readRefreshToken();

      await _identityApi.logout(
        refreshRequest:
            storedRefreshToken != null && storedRefreshToken.isNotEmpty
            ? RefreshRequest(refreshToken: storedRefreshToken)
            : null,
      );
    } catch (_) {
      // Best-effort logout; ignore network/server errors
    } finally {
      await _tokenStorage.clear();
      await _cacheStore.clear();
    }
  }

  /// Permanently deletes authenticated user account and all personal data (Apple 5.1.1(v) & Google Play compliant).
  Future<void> deleteAccount() async {
    await _identityApi.deleteCurrentUser();
    await _tokenStorage.clear();
    await _cacheStore.clear();
  }
}

/// Provides the active [AuthRepository] instance.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final cacheStore = ref.watch(httpCacheStoreProvider);

  return AuthRepository(
    identityApi: api.getIdentityApi(),
    tokenStorage: tokenStorage,
    cacheStore: cacheStore,
    isWeb: kIsWeb,
  );
}

extension on UserProfileResponse {
  AuthenticatedUser toDomain() {
    return AuthenticatedUser(
      id: id,
      handle: handle,
      displayName: displayName.isNotEmpty ? displayName : null,
      email: email,
      avatar: avatar?.toDomain(),
      createdAt: createdAt,
    );
  }
}
