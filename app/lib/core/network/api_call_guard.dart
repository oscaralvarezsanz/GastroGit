import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';

/// Sealed functional Result type representing either success [Ok] or failure [Err].
@immutable
sealed class Result<T, E> {
  const Result();

  bool get isOk => this is Ok<T, E>;
  bool get isErr => this is Err<T, E>;

  R when<R>({
    required R Function(T value) ok,
    required R Function(E error) err,
  }) {
    return switch (this) {
      Ok(:final value) => ok(value),
      Err(:final error) => err(error),
    };
  }

  T unwrapOr(T defaultValue) {
    return switch (this) {
      Ok(:final value) => value,
      Err() => defaultValue,
    };
  }
}

/// Represents a successful operation holding [value].
@immutable
final class Ok<T, E> extends Result<T, E> {
  final T value;

  const Ok(this.value);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ok<T, E> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => 'Ok($value)';
}

/// Represents a failed operation holding [error].
@immutable
final class Err<T, E> extends Result<T, E> {
  final E error;

  const Err(this.error);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Err<T, E> &&
          runtimeType == other.runtimeType &&
          error == other.error;

  @override
  int get hashCode => Object.hash(runtimeType, error);

  @override
  String toString() => 'Err($error)';
}

/// Executes an asynchronous API [call], catching exceptions and returning a typed [Result].
///
/// If [call] succeeds, returns [Ok] wrapping the result.
/// If [DioException] is thrown and its `error` property contains an [AppFailure] (attached
/// by ProblemDetailsInterceptor), returns [Err] wrapping that failure.
/// Otherwise maps to [UnknownFailure].
Future<Result<T, AppFailure>> guardApiCall<T>(Future<T> Function() call) async {
  try {
    final result = await call();
    return Ok(result);
  } on DioException catch (dioException) {
    if (dioException.error is AppFailure) {
      return Err(dioException.error! as AppFailure);
    }
    return Err(
      AppFailure.fromErrorCode(
        null,
        status: dioException.response?.statusCode,
        detail: dioException.message ?? dioException.toString(),
      ),
    );
  } catch (error) {
    return Err(
      AppFailure.fromErrorCode(
        null,
        detail: error.toString(),
      ),
    );
  }
}
