import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:logging/logging.dart';

void main() {
  group('AppEnvironment', () {
    test('parses valid environment values successfully', () {
      final env = AppEnvironment.fromDefines(
        overrides: {
          'API_BASE_URL': 'http://localhost:8080',
          'ENV_NAME': 'local',
          'LOG_LEVEL': 'debug',
        },
        platform: TargetPlatform.macOS,
        isWeb: false,
      );

      expect(env.apiBaseUrl, equals('http://localhost:8080'));
      expect(env.envName, equals(EnvName.local));
      expect(env.logLevel, equals(Level.FINE));
    });

    test('parses staging and prod env names and log levels', () {
      final staging = AppEnvironment.fromDefines(
        overrides: {
          'API_BASE_URL': 'https://staging-api.gastrogit.com',
          'ENV_NAME': 'staging',
          'LOG_LEVEL': 'info',
        },
      );
      expect(staging.envName, equals(EnvName.staging));
      expect(staging.logLevel, equals(Level.INFO));

      final prod = AppEnvironment.fromDefines(
        overrides: {
          'API_BASE_URL': 'https://api.gastrogit.com',
          'ENV_NAME': 'prod',
          'LOG_LEVEL': 'warning',
        },
      );
      expect(prod.envName, equals(EnvName.prod));
      expect(prod.logLevel, equals(Level.WARNING));
    });

    test('throws StateError when API_BASE_URL is missing or empty', () {
      expect(
        () => AppEnvironment.fromDefines(
          overrides: {'API_BASE_URL': '', 'ENV_NAME': 'local'},
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('API_BASE_URL is missing'),
          ),
        ),
      );

      expect(
        () => AppEnvironment.fromDefines(overrides: {}),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('API_BASE_URL is missing'),
          ),
        ),
      );
    });

    test(
      'rewrites localhost and 127.0.0.1 to 10.0.2.2 on Android when env is local',
      () {
        final envLocalhost = AppEnvironment.fromDefines(
          overrides: {
            'API_BASE_URL': 'http://localhost:8080/api/v1',
            'ENV_NAME': 'local',
          },
          platform: TargetPlatform.android,
          isWeb: false,
        );
        expect(envLocalhost.apiBaseUrl, equals('http://10.0.2.2:8080/api/v1'));

        final envIp = AppEnvironment.fromDefines(
          overrides: {
            'API_BASE_URL': 'http://127.0.0.1:8080',
            'ENV_NAME': 'local',
          },
          platform: TargetPlatform.android,
          isWeb: false,
        );
        expect(envIp.apiBaseUrl, equals('http://10.0.2.2:8080'));
      },
    );

    test('does NOT rewrite host on Android if platform is Web', () {
      final env = AppEnvironment.fromDefines(
        overrides: {
          'API_BASE_URL': 'http://localhost:8080',
          'ENV_NAME': 'local',
        },
        platform: TargetPlatform.android,
        isWeb: true,
      );
      expect(env.apiBaseUrl, equals('http://localhost:8080'));
    });

    test('does NOT rewrite host on Android if env is staging or prod', () {
      final staging = AppEnvironment.fromDefines(
        overrides: {
          'API_BASE_URL': 'http://localhost:8080',
          'ENV_NAME': 'staging',
        },
        platform: TargetPlatform.android,
        isWeb: false,
      );
      expect(staging.apiBaseUrl, equals('http://localhost:8080'));
    });

    test('does NOT rewrite host on iOS/macOS/Windows/Linux', () {
      for (final p in [
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        final env = AppEnvironment.fromDefines(
          overrides: {
            'API_BASE_URL': 'http://localhost:8080',
            'ENV_NAME': 'local',
          },
          platform: p,
          isWeb: false,
        );
        expect(
          env.apiBaseUrl,
          equals('http://localhost:8080'),
          reason: 'Failed for platform $p',
        );
      }
    });
  });
}
