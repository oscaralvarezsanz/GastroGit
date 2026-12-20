import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/network/cache_config.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/network/interceptors/auth_interceptor.dart';
import 'package:gastrogit/core/network/interceptors/problem_details_interceptor.dart';
import 'package:gastrogit/core/network/interceptors/retry_interceptor.dart';
import 'package:gastrogit/core/network/web_credentials.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'dio_provider.g.dart';

/// Ergonomic type alias matching ADR-018 casing conventions.
typedef GastroGitApi = GastrogitApi;

/// Provides the active [TokenStorage] implementation.
@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) {
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } on UnimplementedError {
    prefs = null;
  }
  return TokenStorage.create(sharedPreferences: prefs);
}

/// Provides the active [HttpCacheStore] initialized for response caching.
@Riverpod(keepAlive: true)
HttpCacheStore httpCacheStore(Ref ref) {
  return HttpCacheStore.memory();
}

/// Provides a bare [Dio] instance without auth interceptors for token refresh calls.
@Riverpod(keepAlive: true)
Dio refreshDio(Ref ref) {
  final env = ref.watch(environmentProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  dio.httpClientAdapter = createPlatformHttpClientAdapter(
    withCredentials: true,
  );
  return dio;
}

/// Provides the configured production [Dio] HTTP client pipeline (ADR-018 §2 & §3).
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final env = ref.watch(environmentProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final cacheStore = ref.watch(httpCacheStoreProvider);
  final bareRefreshDio = ref.watch(refreshDioProvider);

  final client = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  client.httpClientAdapter = createPlatformHttpClientAdapter(
    withCredentials: true,
  );

  final cacheOptions = createHttpCacheOptions(store: cacheStore.store);

  client.interceptors.addAll([
    AuthInterceptor(
      tokenStorage: tokenStorage,
      refreshDio: bareRefreshDio,
      isWeb: kIsWeb,
      onSessionExpired: () {
        ref.read(authControllerProvider.notifier).handleSessionExpired();
      },
      onSessionCompromised: () {
        ref.read(authControllerProvider.notifier).handleSessionCompromised();
      },
      onClearCache: () {
        cacheStore.clear();
      },
    ),
    HttpCachePolicyInterceptor(defaultOptions: cacheOptions),
    DioCacheInterceptor(options: cacheOptions),
    ProblemDetailsInterceptor(
      onNetworkFailure: () {
        ref
            .read(connectivityControllerProvider.notifier)
            .reportNetworkFailure();
      },
      onNetworkSuccess: () {
        ref
            .read(connectivityControllerProvider.notifier)
            .reportNetworkSuccess();
      },
    ),
    RetryInterceptor(dio: client),
  ]);

  return client;
}

/// Provides the contract-first OpenAPI [GastroGitApi] client (ADR-018 §3).
@Riverpod(keepAlive: true)
GastroGitApi gastroGitApi(Ref ref) {
  final clientDio = ref.watch(dioProvider);
  final env = ref.watch(environmentProvider);
  return GastroGitApi(
    dio: clientDio,
    basePathOverride: env.apiBaseUrl,
    interceptors: const [],
  );
}
