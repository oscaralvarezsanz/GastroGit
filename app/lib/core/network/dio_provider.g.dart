// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$tokenStorageHash() => r'520af9bdacc4b810d42faceae72b52f8e64d7c90';

/// Provides the active [TokenStorage] implementation.
///
/// Copied from [tokenStorage].
@ProviderFor(tokenStorage)
final tokenStorageProvider = Provider<TokenStorage>.internal(
  tokenStorage,
  name: r'tokenStorageProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tokenStorageHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TokenStorageRef = ProviderRef<TokenStorage>;
String _$httpCacheStoreHash() => r'5aebd65fd5fc69e333fb3e4e77d64f1534fa9770';

/// Provides the active [HttpCacheStore] initialized for response caching.
///
/// Copied from [httpCacheStore].
@ProviderFor(httpCacheStore)
final httpCacheStoreProvider = Provider<HttpCacheStore>.internal(
  httpCacheStore,
  name: r'httpCacheStoreProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$httpCacheStoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HttpCacheStoreRef = ProviderRef<HttpCacheStore>;
String _$refreshDioHash() => r'e5e570c9c0b2b72804b6a7bb48a75dfe19d2d2a6';

/// Provides a bare [Dio] instance without auth interceptors for token refresh calls.
///
/// Copied from [refreshDio].
@ProviderFor(refreshDio)
final refreshDioProvider = Provider<Dio>.internal(
  refreshDio,
  name: r'refreshDioProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$refreshDioHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RefreshDioRef = ProviderRef<Dio>;
String _$dioHash() => r'bfe9ca304d496da26efde22e03fb1a7874664dd6';

/// Provides the configured production [Dio] HTTP client pipeline (ADR-018 §2 & §3).
///
/// Copied from [dio].
@ProviderFor(dio)
final dioProvider = Provider<Dio>.internal(
  dio,
  name: r'dioProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dioHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DioRef = ProviderRef<Dio>;
String _$gastroGitApiHash() => r'09abd6428b19099d9787132f9f4d43d33585f68b';

/// Provides the contract-first OpenAPI [GastroGitApi] client (ADR-018 §3).
///
/// Copied from [gastroGitApi].
@ProviderFor(gastroGitApi)
final gastroGitApiProvider = Provider<GastroGitApi>.internal(
  gastroGitApi,
  name: r'gastroGitApiProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$gastroGitApiHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GastroGitApiRef = ProviderRef<GastroGitApi>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
