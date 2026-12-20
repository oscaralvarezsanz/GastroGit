import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/storage/token_storage.dart';

/// Interceptor injecting Bearer JWT headers and managing single-flight 401 token refresh
/// and session revocation under ADR-014 and ADR-018.
class AuthInterceptor extends QueuedInterceptor {
  final TokenStorage tokenStorage;
  final Dio refreshDio;
  final bool isWeb;
  final VoidCallback? onSessionExpired;
  final VoidCallback? onSessionCompromised;
  final VoidCallback? onClearCache;

  Completer<String?>? _refreshCompleter;

  AuthInterceptor({
    required this.tokenStorage,
    required this.refreshDio,
    this.isWeb = kIsWeb,
    this.onSessionExpired,
    this.onSessionCompromised,
    this.onClearCache,
  });

  bool _isAuthEndpoint(String path) {
    return path.startsWith('/api/v1/auth/login') ||
        path.startsWith('/api/v1/auth/register') ||
        path.startsWith('/api/v1/auth/refresh');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_isAuthEndpoint(options.path)) {
      final token = tokenStorage.accessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    if (statusCode != 401) {
      return handler.next(err);
    }

    final isAlreadyRetried = err.requestOptions.extra['auth_retried'] == true;
    final isAuthEndpoint = err.requestOptions.path.startsWith('/api/v1/auth/');
    if (isAlreadyRetried || isAuthEndpoint) {
      return handler.next(err);
    }

    // Check for TOKEN_COMPROMISED (ADR-014 reuse detection)
    if (_isTokenCompromised(err)) {
      await tokenStorage.clear();
      onClearCache?.call();
      onSessionCompromised?.call();
      return handler.next(err);
    }

    // If another request already rotated the access token while this request was in flight,
    // retry immediately with the fresh token without initiating a second refresh call.
    final currentToken = tokenStorage.accessToken;
    final requestAuthHeader =
        err.requestOptions.headers['Authorization'] as String?;
    final expectedHeader = currentToken != null ? 'Bearer $currentToken' : null;

    if (currentToken != null &&
        requestAuthHeader != null &&
        expectedHeader != null &&
        requestAuthHeader != expectedHeader) {
      return _retryRequest(err.requestOptions, currentToken, handler, err);
    }

    // Single-flight token refresh
    String? newAccessToken;
    if (_refreshCompleter != null) {
      newAccessToken = await _refreshCompleter!.future;
    } else {
      final completer = Completer<String?>();
      _refreshCompleter = completer;

      try {
        final storedRefreshToken = await tokenStorage.readRefreshToken();
        if (!isWeb &&
            (storedRefreshToken == null || storedRefreshToken.isEmpty)) {
          await tokenStorage.clear();
          onSessionExpired?.call();
          completer.complete(null);
        } else {
          final requestData =
              storedRefreshToken != null && storedRefreshToken.isNotEmpty
              ? {'refreshToken': storedRefreshToken}
              : <String, dynamic>{};
          final response = await refreshDio.post<dynamic>(
            '/api/v1/auth/refresh',
            data: requestData,
          );

          if (response.statusCode == 200 && response.data != null) {
            final data = _parseResponseData(response.data);
            final access = data['accessToken'] as String?;
            final refresh = data['refreshToken'] as String?;

            tokenStorage.setAccessToken(access);
            if (refresh != null && refresh.isNotEmpty) {
              await tokenStorage.writeRefreshToken(refresh);
            }
            completer.complete(access);
          } else {
            await tokenStorage.clear();
            onSessionExpired?.call();
            completer.complete(null);
          }
        }
      } on DioException catch (refreshErr) {
        if (_isTokenCompromised(refreshErr)) {
          await tokenStorage.clear();
          onClearCache?.call();
          onSessionCompromised?.call();
        } else {
          await tokenStorage.clear();
          onSessionExpired?.call();
        }
        completer.complete(null);
      } catch (_) {
        await tokenStorage.clear();
        onSessionExpired?.call();
        completer.complete(null);
      } finally {
        _refreshCompleter = null;
      }

      newAccessToken = await completer.future;
    }

    if (newAccessToken != null && newAccessToken.isNotEmpty) {
      return _retryRequest(err.requestOptions, newAccessToken, handler, err);
    }

    return handler.next(err);
  }

  Future<void> _retryRequest(
    RequestOptions options,
    String token,
    ErrorInterceptorHandler handler,
    DioException originalErr,
  ) async {
    options.extra['auth_retried'] = true;
    options.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await refreshDio.fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      return handler.next(retryErr);
    } catch (e) {
      return handler.next(originalErr);
    }
  }

  bool _isTokenCompromised(DioException err) {
    if (err.error is TokenCompromisedFailure) return true;
    final data = _parseResponseData(err.response?.data);
    return data['errorCode'] == 'TOKEN_COMPROMISED';
  }

  Map<String, dynamic> _parseResponseData(dynamic rawData) {
    if (rawData is Map<String, dynamic>) return rawData;
    if (rawData is Map) return rawData.cast<String, dynamic>();
    if (rawData is String && rawData.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(rawData);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return decoded.cast<String, dynamic>();
      } catch (_) {}
    }
    return const {};
  }
}
