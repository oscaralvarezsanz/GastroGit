import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/cache_config.dart';
import 'package:gastrogit/core/network/interceptors/problem_details_interceptor.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';

void main() {
  group('HTTP Caching and Offline Behaviour', () {
    late HttpCacheStore httpCacheStore;
    late CacheOptions cacheOptions;
    late Dio dio;

    setUp(() {
      httpCacheStore = HttpCacheStore.memory();
      cacheOptions = createHttpCacheOptions(store: httpCacheStore.store);

      dio = Dio(BaseOptions(baseUrl: 'https://api.gastrogit.com'));
      dio.interceptors.add(
        HttpCachePolicyInterceptor(defaultOptions: cacheOptions),
      );
      dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));
      dio.interceptors.add(ProblemDetailsInterceptor());
    });

    tearDown(() async {
      await httpCacheStore.close();
    });

    test(
      'GET /api/v1/recipes/* caches response and serves cache when offline',
      () async {
        var networkCallCount = 0;
        var simulateOffline = false;

        dio.httpClientAdapter = _MockAdapter((options) {
          if (simulateOffline) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }

          networkCallCount++;
          return ResponseBody.fromString(
            jsonEncode({
              'name': 'Carbonara Clásica',
              'slug': 'carbonara-clasica',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              // standard HTTP date headers to satisfy cache validation
              'date': [HttpDate.format(DateTime.now())],
            },
          );
        });

        // 1. Initial online fetch
        final response1 = await dio.get<Map<String, dynamic>>(
          '/api/v1/recipes/oscar/carbonara-clasica',
        );
        expect(response1.statusCode, 200);
        expect(response1.data?['slug'], 'carbonara-clasica');
        expect(networkCallCount, 1);

        // 2. Go offline
        simulateOffline = true;

        // 3. Subsequent fetch should return cached data seamlessly (ADR-018 §9)
        final response2 = await dio.get<Map<String, dynamic>>(
          '/api/v1/recipes/oscar/carbonara-clasica',
        );
        expect(response2.statusCode, 304);
        expect(response2.data?['slug'], 'carbonara-clasica');
        expect(response2.extra[CacheResponse.fromNetwork], isFalse);

        // 4. Clear cache
        await httpCacheStore.clear();

        // 5. Offline fetch after clear must fail with NetworkFailure
        try {
          await dio.get<dynamic>('/api/v1/recipes/oscar/carbonara-clasica');
          fail('Should throw NetworkFailure when offline and cache cleared');
        } on DioException catch (e) {
          expect(e.error, isA<NetworkFailure>());
        }
      },
    );

    test(
      'GET /api/v1/users/me is strictly noCache and fails when offline',
      () async {
        var simulateOffline = false;

        dio.httpClientAdapter = _MockAdapter((options) {
          if (simulateOffline) {
            throw DioException.connectionError(
              requestOptions: options,
              reason: 'Offline',
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'handle': 'oscar'}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              'date': [HttpDate.format(DateTime.now())],
            },
          );
        });

        final response1 = await dio.get<Map<String, dynamic>>(
          '/api/v1/users/me',
        );
        expect(response1.statusCode, 200);

        simulateOffline = true;
        try {
          await dio.get<dynamic>('/api/v1/users/me');
          fail('Must not serve /users/me from cache');
        } on DioException catch (e) {
          expect(e.error, isA<NetworkFailure>());
        }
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
