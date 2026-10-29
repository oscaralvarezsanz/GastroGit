import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/logging/app_logger.dart';
import 'package:logging/logging.dart';

void main() {
  group('AppLogger', () {
    late List<String> logs;

    setUp(() {
      logs = [];
      AppLogger.init(Level.FINE, isDebug: true, printer: logs.add);
    });

    tearDown(() {
      Logger.root.clearListeners();
    });

    test('logs formatted message when level meets threshold', () {
      final log = Logger('TestLogger');
      log.info('System initialized successfully');

      expect(logs, hasLength(1));
      expect(
        logs.first,
        contains('[INFO] TestLogger: System initialized successfully'),
      );
    });

    test('ignores logs below configured level threshold', () {
      final log = Logger('TestLogger');
      log.finest('Fine trace detail');

      expect(logs, isEmpty);
    });

    test('redacts Authorization bearer header', () {
      final log = Logger('AuthLogger');
      log.info(
        'Sending Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.xyz',
      );

      expect(logs, hasLength(1));
      expect(logs.first, contains('Authorization: [REDACTED]'));
      expect(
        logs.first,
        isNot(contains('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9')),
      );
    });

    test('redacts refreshToken in query and json parameters', () {
      final log = Logger('AuthLogger');
      log.info(
        'Token response: {"refreshToken": "secret_refresh_token_12345", "status": "ok"}',
      );
      log.info('URL: /auth/refresh?refreshToken=xyz789');

      expect(logs, hasLength(2));
      expect(logs[0], contains('"refreshToken": "[REDACTED]"'));
      expect(logs[0], isNot(contains('secret_refresh_token_12345')));
      expect(logs[1], contains('refreshToken=[REDACTED]'));
      expect(logs[1], isNot(contains('xyz789')));
    });

    test('redacts password in logs', () {
      final log = Logger('UserLogger');
      log.info('User payload: password=secretPassword123! and extra');
      log.info('JSON: {"password": "superSecretPassword"}');

      expect(logs, hasLength(2));
      expect(logs[0], contains('password=[REDACTED]'));
      expect(logs[0], isNot(contains('secretPassword123!')));
      expect(logs[1], contains('"password": "[REDACTED]"'));
      expect(logs[1], isNot(contains('superSecretPassword')));
    });

    test('does not log when isDebug is false', () {
      Logger.root.clearListeners();
      logs.clear();
      AppLogger.init(Level.ALL, isDebug: false, printer: logs.add);

      final log = Logger('ProdLogger');
      log.shout('Critical alert');

      expect(logs, isEmpty);
    });
  });
}
