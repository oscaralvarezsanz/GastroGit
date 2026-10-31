@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:logging/logging.dart';
import '../../../helpers/golden_scenarios.dart';

class _GoldenAuthController extends AuthController {
  _GoldenAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _GoldenPreferencesController extends PreferencesController {
  @override
  AppPreferences build() => const AppPreferences(themeMode: ThemeMode.system);
}

void main() {
  final testUser = AuthenticatedUser(
    id: 'user-goldens',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  group('Auth & Settings Screens Golden Tests', () {
    gastroGoldenGroup(
      'Auth and Settings Screens',
      fileName: 'auth_and_settings_screens',
      constraints: const BoxConstraints(),
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
        preferencesControllerProvider.overrideWith(() => _GoldenPreferencesController()),
        authControllerProvider.overrideWith(() => _GoldenAuthController(const AuthState.guest())),
      ],
      [
        GoldenScenario(
          name: 'Welcome Screen',
          child: const SizedBox(
            width: 400,
            height: 700,
            child: WelcomeScreen(),
          ),
        ),
        GoldenScenario(
          name: 'Sign In Screen',
          child: const SizedBox(
            width: 400,
            height: 700,
            child: SignInScreen(),
          ),
        ),
        GoldenScenario(
          name: 'Sign Up Screen',
          child: const SizedBox(
            width: 400,
            height: 750,
            child: SignUpScreen(),
          ),
        ),
        GoldenScenario(
          name: 'Settings Screen (Guest)',
          child: const SizedBox(
            width: 400,
            height: 800,
            child: SettingsScreen(),
          ),
        ),
        GoldenScenario(
          name: 'Settings Screen (Authenticated)',
          child: SizedBox(
            width: 400,
            height: 800,
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => _GoldenAuthController(AuthState.authenticated(user: testUser)),
                ),
              ],
              child: const SettingsScreen(),
            ),
          ),
        ),
        GoldenScenario(
          name: 'Delete Account Screen',
          child: SizedBox(
            width: 400,
            height: 700,
            child: ProviderScope(
              overrides: [
                authControllerProvider.overrideWith(
                  () => _GoldenAuthController(AuthState.authenticated(user: testUser)),
                ),
              ],
              child: const DeleteAccountScreen(),
            ),
          ),
        ),
      ],
    );
  });
}
