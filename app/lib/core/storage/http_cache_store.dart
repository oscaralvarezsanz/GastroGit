import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Manages HTTP response cache storage (Hive on native, MemCacheStore on web/test) (ADR-018 §9).
class HttpCacheStore {
  final CacheStore store;

  const HttpCacheStore._(this.store);

  factory HttpCacheStore.memory([MemCacheStore? store]) =>
      HttpCacheStore._(store ?? MemCacheStore());

  factory HttpCacheStore.hive(
    String directory, {
    String hiveBoxName = 'dio_cache',
  }) =>
      HttpCacheStore._(HiveCacheStore(directory, hiveBoxName: hiveBoxName));

  /// Initializes the appropriate persistent or in-memory cache store based on platform.
  static Future<HttpCacheStore> initialize({
    String? directory,
    bool isWeb = kIsWeb,
  }) async {
    if (isWeb) {
      return HttpCacheStore.memory();
    }

    try {
      final cacheDir = directory ??
          (await getApplicationDocumentsDirectory()).path;
      return HttpCacheStore.hive(cacheDir);
    } catch (_) {
      // Fallback to in-memory store if directory lookup fails (e.g. headless tests)
      return HttpCacheStore.memory();
    }
  }

  /// Wipes all cached responses from storage (on sign-out or account deletion).
  Future<void> clear() async {
    await store.clean(
      priorityOrBelow: CachePriority.high,
      staleOnly: false,
    );
  }

  /// Closes underlying storage handles.
  Future<void> close() async {
    await store.close();
  }
}
