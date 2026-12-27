import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockIdentityApi extends Mock implements IdentityApi {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockHttpCacheStore extends Mock implements HttpCacheStore {}

void main() {
  late MockIdentityApi mockIdentityApi;
  late MockTokenStorage mockTokenStorage;
  late MockHttpCacheStore mockHttpCacheStore;
  late AuthRepository repositoryMobile;
  late AuthRepository repositoryWeb;

  final testUserProfile = UserProfileResponse(
    id: '123e4567-e89b-12d3-a456-426614174000',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    avatar: MediaRef(
      mediaId: 'med-oscar-avatar',
      url: 'https://cdn.example.com/oscar.webp',
    ),
    createdAt: DateTime.utc(2026, 10, 22),
  );

  final testAuthResponse = AuthResponse(
    user: testUserProfile,
    accessToken: 'jwt-access-token-123',
    expiresIn: 900,
    refreshToken: 'raw-refresh-token-456',
  );

  setUpAll(() {
    registerFallbackValue(LoginRequest(handle: 'dummy', password: 'dummy'));
    registerFallbackValue(RegisterRequest(handle: 'dummy', password: 'dummy'));
    registerFallbackValue(RefreshRequest());
  });

  setUp(() {
    mockIdentityApi = MockIdentityApi();
    mockTokenStorage = MockTokenStorage();
    mockHttpCacheStore = MockHttpCacheStore();

    repositoryMobile = AuthRepository(
      identityApi: mockIdentityApi,
      tokenStorage: mockTokenStorage,
      cacheStore: mockHttpCacheStore,
      isWeb: false,
    );

    repositoryWeb = AuthRepository(
      identityApi: mockIdentityApi,
      tokenStorage: mockTokenStorage,
      cacheStore: mockHttpCacheStore,
      isWeb: true,
    );
  });

  group('AuthRepository.signIn', () {
    test('stores access token and refresh token on mobile', () async {
      when(
        () => mockIdentityApi.login(loginRequest: any(named: 'loginRequest')),
      ).thenAnswer(
        (_) async => Response(
          data: testAuthResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/auth/login'),
        ),
      );
      when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
      when(
        () => mockTokenStorage.writeRefreshToken(any()),
      ).thenAnswer((_) async {});

      final user = await repositoryMobile.signIn(
        handle: '  Oscar  ',
        password: 'password123',
      );

      expect(user.handle, 'oscar');
      expect(user.avatar?.mediaId, 'med-oscar-avatar');
      expect(
        AuthenticatedUser.fromJson(user.toJson()).avatar?.mediaId,
        'med-oscar-avatar',
      );
      verify(
        () => mockTokenStorage.setAccessToken('jwt-access-token-123'),
      ).called(1);
      verify(
        () => mockTokenStorage.writeRefreshToken('raw-refresh-token-456'),
      ).called(1);
    });

    test(
      'stores access token and persists fallback refresh token on web',
      () async {
        when(
          () => mockIdentityApi.login(loginRequest: any(named: 'loginRequest')),
        ).thenAnswer(
          (_) async => Response(
            data: testAuthResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/api/v1/auth/login'),
          ),
        );
        when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
        when(
          () => mockTokenStorage.writeRefreshToken(any()),
        ).thenAnswer((_) async {});

        final user = await repositoryWeb.signIn(
          handle: 'oscar',
          password: 'password123',
        );

        expect(user.handle, 'oscar');
        verify(
          () => mockTokenStorage.setAccessToken('jwt-access-token-123'),
        ).called(1);
        verify(
          () => mockTokenStorage.writeRefreshToken('raw-refresh-token-456'),
        ).called(1);
      },
    );
  });

  group('AuthRepository.signUp', () {
    test('registers user and updates token storage', () async {
      when(
        () => mockIdentityApi.register(
          registerRequest: any(named: 'registerRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testAuthResponse,
          statusCode: 201,
          requestOptions: RequestOptions(path: '/api/v1/auth/register'),
        ),
      );
      when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
      when(
        () => mockTokenStorage.writeRefreshToken(any()),
      ).thenAnswer((_) async {});

      final user = await repositoryMobile.signUp(
        handle: 'oscar',
        displayName: 'Oscar Álvarez',
        password: 'password123',
      );

      expect(user.handle, 'oscar');
      expect(user.avatar?.mediaId, 'med-oscar-avatar');
      expect(
        AuthenticatedUser.fromJson(user.toJson()).avatar?.mediaId,
        'med-oscar-avatar',
      );
      verify(
        () => mockTokenStorage.setAccessToken('jwt-access-token-123'),
      ).called(1);
      verify(
        () => mockTokenStorage.writeRefreshToken('raw-refresh-token-456'),
      ).called(1);
    });
  });

  group('AuthRepository.signOut', () {
    test(
      'clears token storage and HTTP cache even if server logout fails',
      () async {
        when(
          () => mockTokenStorage.readRefreshToken(),
        ).thenAnswer((_) async => 'stored-token');
        when(
          () => mockIdentityApi.logout(
            refreshRequest: any(named: 'refreshRequest'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/auth/logout'),
            type: DioExceptionType.badResponse,
            response: Response(
              statusCode: 500,
              requestOptions: RequestOptions(path: '/api/v1/auth/logout'),
            ),
          ),
        );
        when(() => mockTokenStorage.clear()).thenAnswer((_) async {});
        when(() => mockHttpCacheStore.clear()).thenAnswer((_) async {});

        await repositoryMobile.signOut();

        verify(() => mockTokenStorage.clear()).called(1);
        verify(() => mockHttpCacheStore.clear()).called(1);
      },
    );
  });

  group('AuthRepository.deleteAccount', () {
    test('calls deleteCurrentUser, then clears storage and cache', () async {
      when(() => mockIdentityApi.deleteCurrentUser()).thenAnswer(
        (_) async => Response(
          data: null,
          statusCode: 204,
          requestOptions: RequestOptions(path: '/api/v1/users/me'),
        ),
      );
      when(() => mockTokenStorage.clear()).thenAnswer((_) async {});
      when(() => mockHttpCacheStore.clear()).thenAnswer((_) async {});

      await repositoryMobile.deleteAccount();

      verify(() => mockIdentityApi.deleteCurrentUser()).called(1);
      verify(() => mockTokenStorage.clear()).called(1);
      verify(() => mockHttpCacheStore.clear()).called(1);
    });
  });

  group('AuthRepository.restoreSession', () {
    test(
      'mobile returns guest immediately when refresh token is null',
      () async {
        when(
          () => mockTokenStorage.readRefreshToken(),
        ).thenAnswer((_) async => null);

        final state = await repositoryMobile.restoreSession();

        expect(state, const AuthState.guest());
        verifyNever(
          () => mockIdentityApi.refreshAccessToken(
            refreshRequest: any(named: 'refreshRequest'),
          ),
        );
      },
    );

    test(
      'mobile refreshes token when refresh token exists and transitions to authenticated',
      () async {
        when(
          () => mockTokenStorage.readRefreshToken(),
        ).thenAnswer((_) async => 'valid-refresh-token');
        when(
          () => mockIdentityApi.refreshAccessToken(
            refreshRequest: any(named: 'refreshRequest'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: testAuthResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          ),
        );
        when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
        when(
          () => mockTokenStorage.writeRefreshToken(any()),
        ).thenAnswer((_) async {});

        final state = await repositoryMobile.restoreSession();

        expect(state.isAuthenticated, isTrue);
        expect(state.currentUserHandle, 'oscar');
        verify(
          () => mockTokenStorage.setAccessToken('jwt-access-token-123'),
        ).called(1);
      },
    );

    test('web always attempts refresh and returns guest on 401', () async {
      when(
        () => mockTokenStorage.readRefreshToken(),
      ).thenAnswer((_) async => null);
      when(
        () => mockIdentityApi.refreshAccessToken(
          refreshRequest: any(named: 'refreshRequest'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          type: DioExceptionType.badResponse,
          response: Response(
            statusCode: 401,
            requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          ),
        ),
      );
      when(() => mockTokenStorage.clear()).thenAnswer((_) async {});

      final state = await repositoryWeb.restoreSession();

      expect(state, const AuthState.guest());
      verify(() => mockTokenStorage.clear()).called(1);
    });

    test(
      'web sends stored fallback refresh token and persists rotated token',
      () async {
        when(
          () => mockTokenStorage.readRefreshToken(),
        ).thenAnswer((_) async => 'web-fallback-token');
        when(
          () => mockIdentityApi.refreshAccessToken(
            refreshRequest: any(named: 'refreshRequest'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: testAuthResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          ),
        );
        when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
        when(
          () => mockTokenStorage.writeRefreshToken(any()),
        ).thenAnswer((_) async {});

        final state = await repositoryWeb.restoreSession();

        expect(state.isAuthenticated, isTrue);
        verify(
          () => mockIdentityApi.refreshAccessToken(
            refreshRequest: RefreshRequest(refreshToken: 'web-fallback-token'),
          ),
        ).called(1);
        verify(
          () => mockTokenStorage.writeRefreshToken('raw-refresh-token-456'),
        ).called(1);
      },
    );
  });
}
