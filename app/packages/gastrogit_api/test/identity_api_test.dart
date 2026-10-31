import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for IdentityApi
void main() {
  final instance = GastrogitApi().getIdentityApi();

  group(IdentityApi, () {
    // Delete authenticated user account and all personal data
    //
    //Future deleteCurrentUser() async
    test('test deleteCurrentUser', () async {
      // TODO
    });

    // Get current authenticated user profile
    //
    //Future<UserProfileResponse> getCurrentUser() async
    test('test getCurrentUser', () async {
      // TODO
    });

    // Get public user profile by handle
    //
    //Future<PublicUserProfileResponse> getUserByHandle(String handle) async
    test('test getUserByHandle', () async {
      // TODO
    });

    // Sign in with credentials
    //
    //Future<AuthResponse> login(LoginRequest loginRequest) async
    test('test login', () async {
      // TODO
    });

    // Revoke refresh token and log out
    //
    //Future logout({ String gastrogitRefreshToken, RefreshRequest refreshRequest }) async
    test('test logout', () async {
      // TODO
    });

    // Refresh access token using rotating refresh token
    //
    //Future<AuthResponse> refreshAccessToken({ String gastrogitRefreshToken, RefreshRequest refreshRequest }) async
    test('test refreshAccessToken', () async {
      // TODO
    });

    // Register a new user
    //
    //Future<AuthResponse> register(RegisterRequest registerRequest) async
    test('test register', () async {
      // TODO
    });
  });
}
