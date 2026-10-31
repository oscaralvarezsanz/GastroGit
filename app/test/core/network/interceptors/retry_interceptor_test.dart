import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/interceptors/retry_interceptor.dart';

void main() {
  group('RetryInterceptor', () {
    late Dio dio;

    setUp(() {
      dio = Dio();
    });

    test(
      'retries GET failing twice with 503 and succeeds on 3rd attempt',
      () async {
        var attempts = 0;
        dio.httpClientAdapter = _MockAdapter((options) {
          attempts++;
          if (attempts < 3) {
            return ResponseBody.fromString('Service Unavailable', 503);
          }
          return ResponseBody.fromString(
            '{"status": "ok"}',
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        dio.interceptors.add(
          RetryInterceptor(
            dio: dio,
            maxRetries: 3,
            baseDelay: const Duration(milliseconds: 10), // fast for tests
          ),
        );

        final response = await dio.get<dynamic>('/api/v1/recipes');
        expect(response.statusCode, 200);
        expect(attempts, 3);
      },
    );

    test(
      'GET failing 3 times with 503 stops and throws after maxRetries',
      () async {
        var attempts = 0;
        dio.httpClientAdapter = _MockAdapter((options) {
          attempts++;
          return ResponseBody.fromString('Service Unavailable', 503);
        });

        dio.interceptors.add(
          RetryInterceptor(
            dio: dio,
            maxRetries: 3,
            baseDelay: const Duration(milliseconds: 10),
          ),
        );

        try {
          await dio.get<dynamic>('/api/v1/recipes');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.response?.statusCode, 503);
          expect(attempts, 3);
        }
      },
    );

    test(
      'POST failing with 503 fails immediately on attempt 1 without retry',
      () async {
        var attempts = 0;
        dio.httpClientAdapter = _MockAdapter((options) {
          attempts++;
          return ResponseBody.fromString('Service Unavailable', 503);
        });

        dio.interceptors.add(
          RetryInterceptor(
            dio: dio,
            maxRetries: 3,
            baseDelay: const Duration(milliseconds: 10),
          ),
        );

        try {
          await dio.post<dynamic>('/api/v1/recipes', data: {'name': 'Pasta'});
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.response?.statusCode, 503);
          expect(attempts, 1);
        }
      },
    );

    test(
      'GET failing with 400 or 401 fails immediately without retry',
      () async {
        var attempts = 0;
        dio.httpClientAdapter = _MockAdapter((options) {
          attempts++;
          return ResponseBody.fromString('Bad Request', 400);
        });

        dio.interceptors.add(
          RetryInterceptor(
            dio: dio,
            maxRetries: 3,
            baseDelay: const Duration(milliseconds: 10),
          ),
        );

        try {
          await dio.get<dynamic>('/api/v1/recipes');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.response?.statusCode, 400);
          expect(attempts, 1);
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
