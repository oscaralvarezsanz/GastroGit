import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstract storage interface for access and refresh tokens (ADR-014 & ADR-018).
abstract interface class TokenStorage {
  /// Synchronous in-memory access token.
  String? get accessToken;

  /// Sets or clears the in-memory access token.
  void setAccessToken(String? token);

  /// Reads the persisted refresh token (mobile) or null (web).
  Future<String?> readRefreshToken();

  /// Persists the refresh token (mobile) or no-op (web).
  Future<void> writeRefreshToken(String? token);

  /// Clears all token credentials across memory and secure storage.
  Future<void> clear();

  /// Factory creating the platform-appropriate [TokenStorage] implementation.
  factory TokenStorage.create({
    FlutterSecureStorage? secureStorage,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) {
      return WebMemoryTokenStorage();
    }
    return MobileSecureTokenStorage(secureStorage: secureStorage);
  }
}

/// Token storage implementation for mobile/desktop using [FlutterSecureStorage].
class MobileSecureTokenStorage implements TokenStorage {
  static const String refreshTokenKey = 'gastrogit.refresh_token';

  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  final FlutterSecureStorage _secureStorage;
  String? _accessToken;

  MobileSecureTokenStorage({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  @override
  String? get accessToken => _accessToken;

  @override
  void setAccessToken(String? token) {
    _accessToken = token;
  }

  @override
  Future<String?> readRefreshToken() {
    return _secureStorage.read(
      key: refreshTokenKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }

  @override
  Future<void> writeRefreshToken(String? token) async {
    if (token == null) {
      await _secureStorage.delete(
        key: refreshTokenKey,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    } else {
      await _secureStorage.write(
        key: refreshTokenKey,
        value: token,
        aOptions: _androidOptions,
        iOptions: _iosOptions,
      );
    }
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    await _secureStorage.delete(
      key: refreshTokenKey,
      aOptions: _androidOptions,
      iOptions: _iosOptions,
    );
  }
}

/// Token storage implementation for Web clients.
///
/// Under ADR-014 / ADR-018, the browser automatically transmits the HttpOnly
/// `gastrogit_refresh_token` cookie when Dio uses `withCredentials: true`.
/// The refresh token is never stored in browser memory, localStorage or IndexedDB.
class WebMemoryTokenStorage implements TokenStorage {
  String? _accessToken;

  WebMemoryTokenStorage();

  @override
  String? get accessToken => _accessToken;

  @override
  void setAccessToken(String? token) {
    _accessToken = token;
  }

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> writeRefreshToken(String? token) async {}

  @override
  Future<void> clear() async {
    _accessToken = null;
  }
}
