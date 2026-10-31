import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';

void main() {
  group('Result and guardApiCall', () {
    test('returns Ok when call completes successfully', () async {
      final result = await guardApiCall(() async => 'hello');

      expect(result, isA<Ok<String, AppFailure>>());
      expect((result as Ok<String, AppFailure>).value, 'hello');
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
    });

    test(
      'returns Err when call throws DioException with AppFailure in error',
      () async {
        final failure = const NotFoundFailure('Recipe not found');
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/api/v1/recipes/1'),
          error: failure,
        );

        final result = await guardApiCall<String>(() async {
          throw dioException;
        });

        expect(result, isA<Err<String, AppFailure>>());
        expect((result as Err<String, AppFailure>).error, failure);
        expect(result.isOk, isFalse);
        expect(result.isErr, isTrue);
      },
    );

    test(
      'returns Err with UnknownFailure when call throws DioException with non-AppFailure error',
      () async {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/api/v1/recipes/1'),
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/recipes/1'),
            statusCode: 500,
          ),
        );

        final result = await guardApiCall<String>(() async {
          throw dioException;
        });

        expect(result, isA<Err<String, AppFailure>>());
        final err = (result as Err<String, AppFailure>).error;
        expect(err, isA<UnknownFailure>());
        expect((err as UnknownFailure).status, 500);
      },
    );

    test(
      'returns Err with UnknownFailure when call throws generic Exception',
      () async {
        final result = await guardApiCall<String>(() async {
          throw Exception('unexpected disk error');
        });

        expect(result, isA<Err<String, AppFailure>>());
        final err = (result as Err<String, AppFailure>).error;
        expect(err, isA<UnknownFailure>());
        expect(err.detail, contains('unexpected disk error'));
      },
    );

    test('Result pattern matching and equality work as expected', () {
      const ok1 = Ok<int, String>(42);
      const ok2 = Ok<int, String>(42);
      const ok3 = Ok<int, String>(99);
      const err1 = Err<int, String>('oops');
      const err2 = Err<int, String>('oops');

      expect(ok1, equals(ok2));
      expect(ok1, isNot(equals(ok3)));
      expect(ok1, isNot(equals(err1)));
      expect(err1, equals(err2));

      final value = ok1.when(ok: (v) => 'value: $v', err: (e) => 'error: $e');
      expect(value, 'value: 42');

      final errVal = err1.when(ok: (v) => 'value: $v', err: (e) => 'error: $e');
      expect(errVal, 'error: oops');
    });
  });
}
