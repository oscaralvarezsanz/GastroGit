import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// Creates standard [CacheOptions] for GastroGit HTTP response caching (ADR-018 §9).
CacheOptions createHttpCacheOptions({required CacheStore store}) {
  return CacheOptions(
    store: store,
    policy: CachePolicy.noCache,
    hitCacheOnErrorExcept: const [401, 403, 404],
    maxStale: const Duration(days: 7),
    priority: CachePriority.normal,
  );
}

/// Dynamic cache policy interceptor that tags GET /recipes and GET /explore requests
/// with [CachePolicy.refreshForceCache] while strictly enforcing [CachePolicy.noCache]
/// on auth and sensitive user profile endpoints (ADR-018 §9).
class HttpCachePolicyInterceptor extends Interceptor {
  final CacheOptions defaultOptions;

  HttpCachePolicyInterceptor({required this.defaultOptions});

  static bool isCacheableEndpoint(RequestOptions options) {
    if (options.method.toUpperCase() != 'GET') return false;
    final path = options.path;

    // Never cache auth endpoints or user profile mutation / me endpoint
    if (path.startsWith('/api/v1/auth/') ||
        path == '/api/v1/users/me' ||
        path.startsWith('/api/v1/users/me/')) {
      return false;
    }

    // Cache recipe viewing, commit history, and explore discovery
    return path.contains('/api/v1/recipes') || path.contains('/api/v1/explore');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final policy = isCacheableEndpoint(options)
        ? CachePolicy.refreshForceCache
        : CachePolicy.noCache;

    options.extra.addAll(defaultOptions.copyWith(policy: policy).toExtra());
    handler.next(options);
  }
}
