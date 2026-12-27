import 'package:flutter/foundation.dart';

/// Field-level validation error details.
@immutable
class FieldErrorInfo {
  final String field;
  final String message;

  const FieldErrorInfo({required this.field, required this.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldErrorInfo &&
          runtimeType == other.runtimeType &&
          field == other.field &&
          message == other.message;

  @override
  int get hashCode => Object.hash(field, message);

  @override
  String toString() => 'FieldErrorInfo(field: $field, message: $message)';
}

/// Sealed application failure model representing API Problem Details (ADR-016 & ADR-018).
sealed class AppFailure {
  final String? detail;

  const AppFailure([this.detail]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppFailure &&
          runtimeType == other.runtimeType &&
          detail == other.detail;

  @override
  int get hashCode => Object.hash(runtimeType, detail);

  /// Pure mapping from API problem detail `errorCode` to typed [AppFailure].
  ///
  /// Unknown or null error codes map to [UnknownFailure].
  static AppFailure fromErrorCode(
    String? errorCode, {
    int? status,
    List<FieldErrorInfo> fieldErrors = const [],
    String? detail,
    Duration? retryAfter,
  }) {
    return switch (errorCode) {
      'VALIDATION_ERROR' => ValidationFailure(fieldErrors, detail),
      'AUTHENTICATION_FAILED' => UnauthenticatedFailure(detail),
      'TOKEN_COMPROMISED' => TokenCompromisedFailure(detail),
      'ACCESS_DENIED' => ForbiddenFailure(detail),
      'RESOURCE_NOT_FOUND' => NotFoundFailure(detail),
      'NON_FAST_FORWARD' => NonFastForwardFailure(detail),
      'RESOURCE_CONFLICT' => ConflictFailure(detail),
      'RATE_LIMIT_EXCEEDED' => RateLimitedFailure(retryAfter, detail),
      'USER_MEDIA_QUOTA_EXCEEDED' => MediaQuotaExceededFailure(detail),
      'MEDIA_STORAGE_QUOTA_EXCEEDED' => MediaQuotaExceededFailure(detail),
      'INVALID_MEDIA_CONTENT' => InvalidMediaFailure(detail),
      'MEDIA_ACCESS_DENIED' => ForbiddenFailure(detail),
      'MEDIA_NOT_FOUND' => NotFoundFailure(detail),
      'MEDIA_UNAVAILABLE' => MediaUnavailableFailure(detail),
      _ => UnknownFailure(status: status, detail: detail),
    };
  }
}

/// 400 VALIDATION_ERROR with field errors.
class ValidationFailure extends AppFailure {
  final List<FieldErrorInfo> fieldErrors;

  const ValidationFailure(this.fieldErrors, [super.detail]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ValidationFailure &&
          runtimeType == other.runtimeType &&
          listEquals(fieldErrors, other.fieldErrors) &&
          detail == other.detail;

  @override
  int get hashCode => Object.hash(Object.hashAll(fieldErrors), detail);
}

/// 401 AUTHENTICATION_FAILED.
class UnauthenticatedFailure extends AppFailure {
  const UnauthenticatedFailure([super.detail]);
}

/// 401 TOKEN_COMPROMISED (refresh token reuse detected).
class TokenCompromisedFailure extends AppFailure {
  const TokenCompromisedFailure([super.detail]);
}

/// 403 ACCESS_DENIED.
class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure([super.detail]);
}

/// 404 RESOURCE_NOT_FOUND.
class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.detail]);
}

/// 409 NON_FAST_FORWARD.
class NonFastForwardFailure extends AppFailure {
  const NonFastForwardFailure([super.detail]);
}

/// 409 RESOURCE_CONFLICT.
class ConflictFailure extends AppFailure {
  const ConflictFailure([super.detail]);
}

/// 429 RATE_LIMIT_EXCEEDED.
class RateLimitedFailure extends AppFailure {
  final Duration? retryAfter;

  const RateLimitedFailure([this.retryAfter, super.detail]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RateLimitedFailure &&
          runtimeType == other.runtimeType &&
          retryAfter == other.retryAfter &&
          detail == other.detail;

  @override
  int get hashCode => Object.hash(retryAfter, detail);
}

/// 413 USER_MEDIA_QUOTA_EXCEEDED or 507 MEDIA_STORAGE_QUOTA_EXCEEDED.
class MediaQuotaExceededFailure extends AppFailure {
  const MediaQuotaExceededFailure([super.detail]);
}

/// 400 INVALID_MEDIA_CONTENT.
class InvalidMediaFailure extends AppFailure {
  const InvalidMediaFailure([super.detail]);
}

/// 503 MEDIA_UNAVAILABLE.
class MediaUnavailableFailure extends AppFailure {
  const MediaUnavailableFailure([super.detail]);
}

/// Network connectivity failure or timeout.
class NetworkFailure extends AppFailure {
  const NetworkFailure([super.detail]);
}

/// Catch-all unknown failure with optional HTTP status code.
class UnknownFailure extends AppFailure {
  final int? status;

  const UnknownFailure({this.status, String? detail}) : super(detail);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnknownFailure &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          detail == other.detail;

  @override
  int get hashCode => Object.hash(status, detail);
}
