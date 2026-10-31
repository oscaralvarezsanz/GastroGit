import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/domain/handle_validator.dart';

void main() {
  group('HandleValidator', () {
    test('normalizes whitespace and uppercase characters', () {
      expect(HandleValidator.normalize('  Chef-1  '), 'chef-1');
    });

    test('valid handles pass validation', () {
      expect(HandleValidator.validate('oscar'), isNull);
      expect(HandleValidator.validate('chef-1'), isNull);
      expect(HandleValidator.validate('a-b-c'), isNull);
      expect(HandleValidator.validate('valid-handle-123'), isNull);
    });

    test('invalid handles return error reason', () {
      expect(HandleValidator.validate(''), isNotNull);
      expect(HandleValidator.validate('ab'), isNotNull); // < 3 chars
      expect(HandleValidator.validate('a' * 31), isNotNull); // > 30 chars
      expect(HandleValidator.validate('-oscar'), isNotNull); // leading hyphen
      expect(HandleValidator.validate('oscar-'), isNotNull); // trailing hyphen
      expect(
        HandleValidator.validate('oscar--1'),
        isNotNull,
      ); // consecutive hyphens
      expect(
        HandleValidator.validate('chef_1'),
        isNotNull,
      ); // underscore not allowed
      expect(HandleValidator.validate('chef 1'), isNotNull); // internal space
    });

    test('rejects all 19 reserved handles', () {
      const reserved = [
        'admin',
        'api',
        'auth',
        'explore',
        'health',
        'login',
        'logout',
        'me',
        'null',
        'profile',
        'recipes',
        'register',
        'root',
        'search',
        'settings',
        'signup',
        'system',
        'undefined',
        'users',
      ];
      for (final handle in reserved) {
        expect(HandleValidator.validate(handle), isNotNull);
        expect(HandleValidator.validate(handle.toUpperCase()), isNotNull);
      }
    });

    test('validates display name and password', () {
      expect(HandleValidator.validateDisplayName(null), isNull);
      expect(HandleValidator.validateDisplayName(''), isNull);
      expect(HandleValidator.validateDisplayName('Chef Mario'), isNull);
      expect(HandleValidator.validateDisplayName('a' * 81), isNotNull);

      expect(
        HandleValidator.validatePassword('1234567'),
        isNotNull,
      ); // < 8 chars
      expect(HandleValidator.validatePassword('password123'), isNull);
      expect(
        HandleValidator.validatePassword('a' * 129),
        isNotNull,
      ); // > 128 chars
    });
  });
}
