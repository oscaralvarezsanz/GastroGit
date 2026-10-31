import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/network/cache_config.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/core/network/interceptors/auth_interceptor.dart';
import 'package:gastrogit/core/network/interceptors/problem_details_interceptor.dart';
import 'package:gastrogit/core/network/interceptors/retry_interceptor.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:logging/logging.dart';

void main() {
  group('DioProvider & GastroGitApiProvider', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          environmentProvider.overrideWithValue(
            const AppEnvironment(
              apiBaseUrl: 'https://test.gastrogit.com',
              envName: EnvName.local,
              logLevel: Level.INFO,
            ),
          ),
          httpCacheStoreProvider.overrideWithValue(HttpCacheStore.memory()),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('tokenStorageProvider provides a TokenStorage instance', () {
      final storage = container.read(tokenStorageProvider);
      expect(storage, isA<TokenStorage>());
    });

    test('dioProvider configures baseUrl and pipeline interceptors', () {
      final dio = container.read(dioProvider);

      expect(dio.options.baseUrl, 'https://test.gastrogit.com');
      expect(dio.interceptors.any((i) => i is AuthInterceptor), isTrue);
      expect(
        dio.interceptors.any((i) => i is HttpCachePolicyInterceptor),
        isTrue,
      );
      expect(dio.interceptors.any((i) => i is DioCacheInterceptor), isTrue);
      expect(
        dio.interceptors.any((i) => i is ProblemDetailsInterceptor),
        isTrue,
      );
      expect(dio.interceptors.any((i) => i is RetryInterceptor), isTrue);
    });

    test(
      'gastroGitApiProvider provides GastroGitApi initialized with dioProvider',
      () {
        final api = container.read(gastroGitApiProvider);
        expect(api, isA<GastroGitApi>());
        expect(api.dio.options.baseUrl, 'https://test.gastrogit.com');
      },
    );
  });
}
