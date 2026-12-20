import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/interceptors/auth_interceptor.dart';
import 'package:gastrogit/core/network/interceptors/problem_details_interceptor.dart';
import 'package:gastrogit/core/storage/token_storage.dart';

class InMemoryTokenStorage implements TokenStorage {
  @override
  String? accessToken;
  String? refreshToken;
  int clearCallCount = 0;

  InMemoryTokenStorage({this.accessToken, this.refreshToken});

  @override
  void setAccessToken(String? token) => accessToken = token;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> writeRefreshToken(String? token) async => refreshToken = token;

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
    clearCallCount++;
  }
}

void main() {
  group('AuthInterceptor', () {
    late InMemoryTokenStorage tokenStorage;
    late Dio appDio;
    late Dio refreshDio;
    late bool sessionExpiredCalled;
    late bool sessionCompromisedCalled;
    late bool clearCacheCalled;

    setUp(() {
      tokenStorage = InMemoryTokenStorage(
        accessToken: 'initial_access_jwt',
        refreshToken: 'initial_refresh_token',
      );
      sessionExpiredCalled = false;
      sessionCompromisedCalled = false;
      clearCacheCalled = false;

      refreshDio = Dio(BaseOptions(baseUrl: 'https://api.gastrogit.com'));
      appDio = Dio(BaseOptions(baseUrl: 'https://api.gastrogit.com'));

      final authInterceptor = AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: refreshDio,
        isWeb: false,
        onSessionExpired: () => sessionExpiredCalled = true,
        onSessionCompromised: () => sessionCompromisedCalled = true,
        onClearCache: () => clearCacheCalled = true,
      );

      appDio.interceptors.add(authInterceptor);
      appDio.interceptors.add(ProblemDetailsInterceptor());
    });

    test('attaches Bearer accessToken header when present', () async {
      String? capturedAuthHeader;
      appDio.httpClientAdapter = _MockAdapter((options) {
        capturedAuthHeader = options.headers['Authorization'] as String?;
        return ResponseBody.fromString(
          jsonEncode({'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      await appDio.get<dynamic>('/api/v1/recipes');
      expect(capturedAuthHeader, 'Bearer initial_access_jwt');
    });

    test(
      'skips auth header on auth endpoints (login, register, refresh)',
      () async {
        final capturedHeaders = <String, String?>{};
        appDio.httpClientAdapter = _MockAdapter((options) {
          capturedHeaders[options.path] =
              options.headers['Authorization'] as String?;
          return ResponseBody.fromString(
            jsonEncode({'ok': true}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        await appDio.post<dynamic>('/api/v1/auth/login');
        await appDio.post<dynamic>('/api/v1/auth/register');
        await appDio.post<dynamic>('/api/v1/auth/refresh');

        expect(capturedHeaders['/api/v1/auth/login'], isNull);
        expect(capturedHeaders['/api/v1/auth/register'], isNull);
        expect(capturedHeaders['/api/v1/auth/refresh'], isNull);
      },
    );

    test(
      '3 concurrent requests receiving 401 trigger exactly 1 refresh call and then all succeed',
      () async {
        var refreshCallCount = 0;

        final adapter = _MockAdapter((options) {
          if (options.path.contains('/api/v1/auth/refresh')) {
            refreshCallCount++;
            return ResponseBody.fromString(
              jsonEncode({
                'accessToken': 'new_rotated_jwt',
                'refreshToken': 'new_rotated_refresh_token',
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          final authHeader = options.headers['Authorization'] as String?;
          if (authHeader == 'Bearer initial_access_jwt') {
            return ResponseBody.fromString(
              jsonEncode({
                'status': 401,
                'errorCode': 'AUTHENTICATION_FAILED',
                'detail': 'Token expired',
              }),
              401,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          // When retried with new token
          if (authHeader == 'Bearer new_rotated_jwt') {
            return ResponseBody.fromString(
              jsonEncode({'path': options.path, 'data': 'success'}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          return ResponseBody.fromString('Unauthorized', 401);
        });

        refreshDio.httpClientAdapter = adapter;
        appDio.httpClientAdapter = adapter;

        // Fire 3 concurrent requests
        final results = await Future.wait([
          appDio.get<dynamic>('/api/v1/recipes/1'),
          appDio.get<dynamic>('/api/v1/recipes/2'),
          appDio.get<dynamic>('/api/v1/recipes/3'),
        ]);

        expect(refreshCallCount, 1, reason: 'Only 1 refresh call must be made');
        expect(results[0].statusCode, 200);
        expect(results[1].statusCode, 200);
        expect(results[2].statusCode, 200);
        expect(tokenStorage.accessToken, 'new_rotated_jwt');
        expect(tokenStorage.refreshToken, 'new_rotated_refresh_token');
        expect(sessionExpiredCalled, isFalse);
        expect(sessionCompromisedCalled, isFalse);
      },
    );

    test(
      '401 with TOKEN_COMPROMISED clears storage, clears cache, and triggers onSessionCompromised without calling refresh',
      () async {
        var refreshCallCount = 0;
        refreshDio.httpClientAdapter = _MockAdapter((options) {
          refreshCallCount++;
          return ResponseBody.fromString('{}', 200);
        });

        appDio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            jsonEncode({
              'status': 401,
              'errorCode': 'TOKEN_COMPROMISED',
              'detail': 'Token reuse detected',
            }),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        try {
          await appDio.get<dynamic>('/api/v1/recipes/1');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.error, isA<TokenCompromisedFailure>());
          expect(
            refreshCallCount,
            0,
            reason: 'Must not call refresh on TOKEN_COMPROMISED',
          );
          expect(tokenStorage.clearCallCount, 1);
          expect(sessionCompromisedCalled, isTrue);
          expect(clearCacheCalled, isTrue);
        }
      },
    );

    test(
      'Failed refresh call clears storage and triggers onSessionExpired',
      () async {
        refreshDio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            jsonEncode({
              'status': 401,
              'errorCode': 'AUTHENTICATION_FAILED',
              'detail': 'Refresh token expired',
            }),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        appDio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            jsonEncode({
              'status': 401,
              'errorCode': 'AUTHENTICATION_FAILED',
              'detail': 'Access token expired',
            }),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        try {
          await appDio.get<dynamic>('/api/v1/recipes/1');
          fail('Should throw');
        } on DioException catch (_) {
          expect(tokenStorage.clearCallCount, 1);
          expect(sessionExpiredCalled, isTrue);
        }
      },
    );

    test(
      'web 401 refresh sends stored fallback refreshToken when available and persists rotated token',
      () async {
        final webStorage = InMemoryTokenStorage(
          accessToken: 'expired_web_jwt',
          refreshToken: 'web_fallback_refresh',
        );
        final webRefreshDio = Dio(
          BaseOptions(baseUrl: 'https://api.gastrogit.com'),
        );
        final webDio = Dio(BaseOptions(baseUrl: 'https://api.gastrogit.com'));
        webDio.interceptors.add(
          AuthInterceptor(
            tokenStorage: webStorage,
            refreshDio: webRefreshDio,
            isWeb: true,
          ),
        );

        dynamic capturedRefreshBody;
        final adapter = _MockAdapter((options) {
          if (options.path.contains('/api/v1/auth/refresh')) {
            capturedRefreshBody = options.data;
            return ResponseBody.fromString(
              jsonEncode({
                'accessToken': 'fresh_web_jwt',
                'refreshToken': 'rotated_web_refresh',
              }),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          if (options.headers['Authorization'] == 'Bearer expired_web_jwt') {
            return ResponseBody.fromString(
              jsonEncode({'status': 401}),
              401,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }

          return ResponseBody.fromString(
            jsonEncode({'ok': true}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        webRefreshDio.httpClientAdapter = adapter;
        webDio.httpClientAdapter = adapter;

        final response = await webDio.get<dynamic>('/api/v1/recipes/1');

        expect(response.statusCode, 200);
        expect(capturedRefreshBody, {'refreshToken': 'web_fallback_refresh'});
        expect(webStorage.accessToken, 'fresh_web_jwt');
        expect(webStorage.refreshToken, 'rotated_web_refresh');
      },
    );
  });
}

class _MockAdapter implements HttpClientAdapter {
  final FutureOr<ResponseBody> Function(RequestOptions options) _handler;

  _MockAdapter(this._handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
