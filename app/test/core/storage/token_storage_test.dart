import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('TokenStorage', () {
    group('MobileSecureTokenStorage', () {
      late MockFlutterSecureStorage mockSecureStorage;
      late MobileSecureTokenStorage storage;

      setUp(() {
        mockSecureStorage = MockFlutterSecureStorage();
        storage = MobileSecureTokenStorage(secureStorage: mockSecureStorage);
      });

      test('manages access token purely in-memory', () {
        expect(storage.accessToken, isNull);

        storage.setAccessToken('access_token_123');
        expect(storage.accessToken, 'access_token_123');

        storage.setAccessToken(null);
        expect(storage.accessToken, isNull);

        verifyZeroInteractions(mockSecureStorage);
      });

      test('readRefreshToken reads from secure storage', () async {
        when(
          () => mockSecureStorage.read(
            key: 'gastrogit.refresh_token',
            aOptions: any(named: 'aOptions'),
            iOptions: any(named: 'iOptions'),
          ),
        ).thenAnswer((_) async => 'stored_refresh_token');

        final token = await storage.readRefreshToken();
        expect(token, 'stored_refresh_token');
        verify(
          () => mockSecureStorage.read(
            key: 'gastrogit.refresh_token',
            aOptions: any(named: 'aOptions'),
            iOptions: any(named: 'iOptions'),
          ),
        ).called(1);
      });

      test(
        'writeRefreshToken writes to secure storage when non-null',
        () async {
          when(
            () => mockSecureStorage.write(
              key: 'gastrogit.refresh_token',
              value: 'new_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).thenAnswer((_) async {});

          await storage.writeRefreshToken('new_token');
          verify(
            () => mockSecureStorage.write(
              key: 'gastrogit.refresh_token',
              value: 'new_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).called(1);
        },
      );

      test(
        'writeRefreshToken deletes key from secure storage when null',
        () async {
          when(
            () => mockSecureStorage.delete(
              key: 'gastrogit.refresh_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).thenAnswer((_) async {});

          await storage.writeRefreshToken(null);
          verify(
            () => mockSecureStorage.delete(
              key: 'gastrogit.refresh_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).called(1);
        },
      );

      test(
        'clear removes in-memory access token and deletes refresh token from secure storage',
        () async {
          storage.setAccessToken('active_jwt');
          when(
            () => mockSecureStorage.delete(
              key: 'gastrogit.refresh_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).thenAnswer((_) async {});

          await storage.clear();

          expect(storage.accessToken, isNull);
          verify(
            () => mockSecureStorage.delete(
              key: 'gastrogit.refresh_token',
              aOptions: any(named: 'aOptions'),
              iOptions: any(named: 'iOptions'),
            ),
          ).called(1);
        },
      );
    });

    group('WebMemoryTokenStorage', () {
      late WebMemoryTokenStorage storage;

      setUp(() {
        storage = WebMemoryTokenStorage();
      });

      test('manages access token in-memory', () {
        expect(storage.accessToken, isNull);
        storage.setAccessToken('web_jwt');
        expect(storage.accessToken, 'web_jwt');
      });

      test('readRefreshToken returns null initially', () async {
        final token = await storage.readRefreshToken();
        expect(token, isNull);
      });

      test(
        'writeRefreshToken stores token in memory and clear removes it',
        () async {
          await storage.writeRefreshToken('web_fallback_token');
          expect(await storage.readRefreshToken(), 'web_fallback_token');

          await storage.clear();
          expect(await storage.readRefreshToken(), isNull);
        },
      );

      test(
        'persists refresh token to SharedPreferences when provided',
        () async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          final persistentStorage = WebMemoryTokenStorage(
            sharedPreferences: prefs,
          );

          await persistentStorage.writeRefreshToken('persisted_web_token');

          final reloadedStorage = WebMemoryTokenStorage(
            sharedPreferences: prefs,
          );
          expect(
            await reloadedStorage.readRefreshToken(),
            'persisted_web_token',
          );

          await reloadedStorage.clear();
          expect(await reloadedStorage.readRefreshToken(), isNull);
        },
      );

      test('clear resets in-memory access token', () async {
        storage.setAccessToken('web_jwt');
        await storage.clear();
        expect(storage.accessToken, isNull);
      });
    });
  });
}
