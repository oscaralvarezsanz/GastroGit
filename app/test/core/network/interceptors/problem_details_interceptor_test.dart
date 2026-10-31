import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/interceptors/problem_details_interceptor.dart';

void main() {
  group('ProblemDetailsInterceptor', () {
    late Dio dio;
    bool networkFailureReported = false;
    bool networkSuccessReported = false;

    setUp(() {
      networkFailureReported = false;
      networkSuccessReported = false;
      dio = Dio();
      dio.interceptors.add(
        ProblemDetailsInterceptor(
          onNetworkFailure: () => networkFailureReported = true,
          onNetworkSuccess: () => networkSuccessReported = true,
        ),
      );
    });

    test(
      'maps connectionError to NetworkFailure and reports network failure',
      () async {
        dio.httpClientAdapter = _MockAdapter((options) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'No internet',
          );
        });

        try {
          await dio.get<dynamic>('/test');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.error, isA<NetworkFailure>());
          expect(networkFailureReported, isTrue);
        }
      },
    );

    test('maps connectionTimeout to NetworkFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
          message: 'Timeout',
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<NetworkFailure>());
        expect(networkFailureReported, isTrue);
      }
    });

    test(
      'maps VALIDATION_ERROR with fieldErrors to ValidationFailure',
      () async {
        dio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            jsonEncode({
              'type': 'about:blank',
              'title': 'Bad Request',
              'status': 400,
              'detail': 'Invalid recipe data',
              'errorCode': 'VALIDATION_ERROR',
              'fieldErrors': [
                {'field': 'name', 'message': 'Name is required'},
                {'field': 'description', 'message': 'Too long'},
              ],
            }),
            400,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        try {
          await dio.get<dynamic>('/test');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.error, isA<ValidationFailure>());
          final failure = e.error as ValidationFailure;
          expect(failure.detail, 'Invalid recipe data');
          expect(
            failure.fieldErrors,
            equals([
              const FieldErrorInfo(field: 'name', message: 'Name is required'),
              const FieldErrorInfo(field: 'description', message: 'Too long'),
            ]),
          );
        }
      },
    );

    test('maps AUTHENTICATION_FAILED to UnauthenticatedFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 401,
            'errorCode': 'AUTHENTICATION_FAILED',
            'detail': 'Invalid credentials',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<UnauthenticatedFailure>());
        expect((e.error as AppFailure).detail, 'Invalid credentials');
      }
    });

    test('maps TOKEN_COMPROMISED to TokenCompromisedFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 401,
            'errorCode': 'TOKEN_COMPROMISED',
            'detail': 'Token reused',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<TokenCompromisedFailure>());
      }
    });

    test('maps ACCESS_DENIED to ForbiddenFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 403,
            'errorCode': 'ACCESS_DENIED',
            'detail': 'Forbidden',
          }),
          403,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<ForbiddenFailure>());
      }
    });

    test('maps RESOURCE_NOT_FOUND to NotFoundFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 404,
            'errorCode': 'RESOURCE_NOT_FOUND',
            'detail': 'Not found',
          }),
          404,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<NotFoundFailure>());
      }
    });

    test('maps NON_FAST_FORWARD to NonFastForwardFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 409,
            'errorCode': 'NON_FAST_FORWARD',
            'detail': 'Non fast forward commit',
          }),
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<NonFastForwardFailure>());
      }
    });

    test('maps RESOURCE_CONFLICT to ConflictFailure', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({
            'status': 409,
            'errorCode': 'RESOURCE_CONFLICT',
            'detail': 'Slug already exists',
          }),
          409,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get<dynamic>('/test');
        fail('Should throw');
      } on DioException catch (e) {
        expect(e.error, isA<ConflictFailure>());
      }
    });

    test(
      'maps RATE_LIMIT_EXCEEDED with Retry-After header to RateLimitedFailure',
      () async {
        dio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            jsonEncode({
              'status': 429,
              'errorCode': 'RATE_LIMIT_EXCEEDED',
              'detail': 'Too many requests',
            }),
            429,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
              'retry-after': ['30'],
            },
          );
        });

        try {
          await dio.get<dynamic>('/test');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.error, isA<RateLimitedFailure>());
          final failure = e.error as RateLimitedFailure;
          expect(failure.retryAfter, equals(const Duration(seconds: 30)));
        }
      },
    );

    test(
      'maps malformed response body or unknown 500 error to UnknownFailure',
      () async {
        dio.httpClientAdapter = _MockAdapter((options) {
          return ResponseBody.fromString(
            'Internal Server Error (non-json)',
            500,
            headers: {
              Headers.contentTypeHeader: ['text/plain'],
            },
          );
        });

        try {
          await dio.get<dynamic>('/test');
          fail('Should throw');
        } on DioException catch (e) {
          expect(e.error, isA<UnknownFailure>());
          expect((e.error as UnknownFailure).status, 500);
        }
      },
    );

    test('successful 200 response signals network success', () async {
      dio.httpClientAdapter = _MockAdapter((options) {
        return ResponseBody.fromString(
          jsonEncode({'message': 'ok'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await dio.get<Map<String, dynamic>>('/test');
      expect(response.statusCode, 200);
      expect(networkSuccessReported, isTrue);
    });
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
