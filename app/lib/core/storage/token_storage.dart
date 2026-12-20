import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    SharedPreferences? sharedPreferences,
    bool isWeb = kIsWeb,
  }) {
    if (isWeb) {
      return WebMemoryTokenStorage(sharedPreferences: sharedPreferences);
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
/// Uses the HttpOnly `gastrogit_refresh_token` cookie when available and persists
/// a fallback refresh token in [SharedPreferences] for cross-origin deployments
/// (e.g. GitHub Pages -> Render) where browsers block third-party cookies.
class WebMemoryTokenStorage implements TokenStorage {
  static const String webRefreshTokenKey = 'gastrogit.web.refresh_token';

  final SharedPreferences? _sharedPreferences;
  String? _accessToken;
  String? _refreshToken;

  WebMemoryTokenStorage({SharedPreferences? sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  @override
  String? get accessToken => _accessToken;

  @override
  void setAccessToken(String? token) {
    _accessToken = token;
  }

  @override
  Future<String?> readRefreshToken() async {
    if (_sharedPreferences != null) {
      return _sharedPreferences.getString(webRefreshTokenKey);
    }
    return _refreshToken;
  }

  @override
  Future<void> writeRefreshToken(String? token) async {
    _refreshToken = token;
    if (_sharedPreferences != null) {
      if (token == null || token.isEmpty) {
        await _sharedPreferences.remove(webRefreshTokenKey);
      } else {
        await _sharedPreferences.setString(webRefreshTokenKey, token);
      }
    }
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    if (_sharedPreferences != null) {
      await _sharedPreferences.remove(webRefreshTokenKey);
    }
  }
}
