import 'dart:async';
import 'package:dio/dio.dart';

/// Interceptor executing exponential backoff retries exclusively on idempotent GET requests
/// failing due to connection errors or transient server errors (502, 503, 504) (ADR-018 §9).
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxAttempts;
  final Duration baseDelay;

  RetryInterceptor({
    required this.dio,
    int? maxRetries,
    int? maxAttempts,
    this.baseDelay = const Duration(milliseconds: 300),
  }) : maxAttempts = maxAttempts ?? maxRetries ?? 3;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only retry GET requests (ADR-018: writes never queue/retry automatically)
    if (err.requestOptions.method.toUpperCase() != 'GET') {
      return handler.next(err);
    }

    final isNetworkError =
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout;

    final statusCode = err.response?.statusCode;
    final isTransientServerError =
        statusCode == 502 || statusCode == 503 || statusCode == 504;

    if (!isNetworkError && !isTransientServerError) {
      return handler.next(err);
    }

    final currentAttempt =
        (err.requestOptions.extra['attempt_count'] as int?) ?? 1;
    if (currentAttempt >= maxAttempts) {
      return handler.next(err);
    }

    final delay = baseDelay * (1 << (currentAttempt - 1));
    await Future<void>.delayed(delay);

    final requestOptions = err.requestOptions;
    requestOptions.extra['attempt_count'] = currentAttempt + 1;

    try {
      final response = await dio.fetch<dynamic>(requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    } catch (e) {
      return handler.next(err);
    }
  }
}
