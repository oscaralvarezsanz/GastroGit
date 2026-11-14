import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logging/logging.dart';

part 'app_environment.freezed.dart';

/// Target environments supported by the application.
enum EnvName { local, staging, prod }

/// Typed application environment configuration parsed from `--dart-define` / `--dart-define-from-file`.
@freezed
class AppEnvironment with _$AppEnvironment {
  const factory AppEnvironment({
    required String apiBaseUrl,
    required EnvName envName,
    required Level logLevel,
    @Default('1.0.0') String appVersion,
  }) = _AppEnvironment;

  /// Creates an [AppEnvironment] from environment variables or optional [overrides].
  ///
  /// Throws a [StateError] if `API_BASE_URL` is missing or empty.
  /// On Android (`!isWeb && defaultTargetPlatform == TargetPlatform.android`) with [EnvName.local],
  /// `localhost` and `127.0.0.1` in the base URL are rewritten to `10.0.2.2`.
  factory AppEnvironment.fromDefines({
    Map<String, String>? overrides,
    TargetPlatform? platform,
    bool isWeb = kIsWeb,
  }) {
    final rawBaseUrl =
        overrides?['API_BASE_URL'] ??
        const String.fromEnvironment('API_BASE_URL');

    if (rawBaseUrl.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is missing. Please provide it via '
        '--dart-define-from-file=env/<env>.json or --dart-define=API_BASE_URL=...',
      );
    }

    final rawEnv =
        overrides?['ENV_NAME'] ??
        const String.fromEnvironment('ENV_NAME', defaultValue: 'local');
    final envName = switch (rawEnv.toLowerCase()) {
      'staging' => EnvName.staging,
      'prod' || 'production' => EnvName.prod,
      _ => EnvName.local,
    };

    final rawLogLevel =
        overrides?['LOG_LEVEL'] ??
        const String.fromEnvironment('LOG_LEVEL', defaultValue: 'info');
    final logLevel = switch (rawLogLevel.toLowerCase()) {
      'all' => Level.ALL,
      'finest' => Level.FINEST,
      'finer' => Level.FINER,
      'fine' || 'debug' => Level.FINE,
      'config' => Level.CONFIG,
      'info' => Level.INFO,
      'warning' || 'warn' => Level.WARNING,
      'severe' || 'error' => Level.SEVERE,
      'shout' => Level.SHOUT,
      'off' => Level.OFF,
      _ => Level.INFO,
    };

    var apiBaseUrl = rawBaseUrl.trim();
    final effectivePlatform = platform ?? defaultTargetPlatform;
    if (!isWeb &&
        effectivePlatform == TargetPlatform.android &&
        envName == EnvName.local) {
      final uri = Uri.tryParse(apiBaseUrl);
      if (uri != null && (uri.host == 'localhost' || uri.host == '127.0.0.1')) {
        final newUri = uri.replace(host: '10.0.2.2');
        apiBaseUrl = newUri.toString();
        // Preserve no trailing slash if original didn't have one
        if (!rawBaseUrl.trim().endsWith('/') && apiBaseUrl.endsWith('/')) {
          apiBaseUrl = apiBaseUrl.substring(0, apiBaseUrl.length - 1);
        }
      }
    }

    final rawAppVersion =
        overrides?['APP_VERSION'] ??
        const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0');
    final appVersion = rawAppVersion.trim().isEmpty
        ? '1.0.0'
        : rawAppVersion.trim();

    return AppEnvironment(
      apiBaseUrl: apiBaseUrl,
      envName: envName,
      logLevel: logLevel,
      appVersion: appVersion,
    );
  }
}
