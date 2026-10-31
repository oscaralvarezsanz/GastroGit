import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:gastrogit/core/errors/app_failure.dart';

/// Interceptor mapping RFC 9457 Problem Details responses and connection errors
/// to typed [AppFailure] instances attached to [DioException.error] (ADR-016 & ADR-018).
class ProblemDetailsInterceptor extends Interceptor {
  final void Function()? onNetworkFailure;
  final void Function()? onNetworkSuccess;

  ProblemDetailsInterceptor({
    this.onNetworkFailure,
    this.onNetworkSuccess,
  });

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      onNetworkSuccess?.call();
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final appFailure = _mapToAppFailure(err);

    // Modify error on DioException
    final modifiedError = err.copyWith(error: appFailure);
    handler.next(modifiedError);
  }

  AppFailure _mapToAppFailure(DioException err) {
    // 1. Connection / Timeout failures
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      onNetworkFailure?.call();
      return const NetworkFailure();
    }

    // 2. Response errors
    final response = err.response;
    if (response != null) {
      final dynamic rawData = response.data;
      Map<String, dynamic>? data;

      if (rawData is Map<String, dynamic>) {
        data = rawData;
      } else if (rawData is Map) {
        data = rawData.cast<String, dynamic>();
      } else if (rawData is String && rawData.trim().startsWith('{')) {
        try {
          final decoded = jsonDecode(rawData);
          if (decoded is Map<String, dynamic>) {
            data = decoded;
          }
        } catch (_) {
          // Non-JSON string body
        }
      }

      if (data != null) {
        final errorCode = data['errorCode'] as String?;
        final status = (data['status'] as num?)?.toInt() ?? response.statusCode;
        final detail = data['detail'] as String?;

        final fieldErrors = <FieldErrorInfo>[];
        final rawFieldErrors = data['fieldErrors'];
        if (rawFieldErrors is List) {
          for (final item in rawFieldErrors) {
            if (item is Map) {
              fieldErrors.add(
                FieldErrorInfo(
                  field: item['field']?.toString() ?? '',
                  message: item['message']?.toString() ?? '',
                ),
              );
            }
          }
        }

        Duration? retryAfter;
        final retryAfterHeader = response.headers.value('retry-after');
        if (retryAfterHeader != null) {
          final seconds = int.tryParse(retryAfterHeader);
          if (seconds != null) {
            retryAfter = Duration(seconds: seconds);
          }
        }

        return AppFailure.fromErrorCode(
          errorCode,
          status: status,
          fieldErrors: fieldErrors,
          detail: detail,
          retryAfter: retryAfter,
        );
      }

      return AppFailure.fromErrorCode(
        null,
        status: response.statusCode,
        detail: err.message,
      );
    }

    return AppFailure.fromErrorCode(
      null,
      detail: err.message,
    );
  }
}
