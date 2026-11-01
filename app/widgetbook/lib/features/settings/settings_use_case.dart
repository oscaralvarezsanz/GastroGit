import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _FakePreferencesController extends PreferencesController {
  @override
  AppPreferences build() => const AppPreferences(themeMode: ThemeMode.system);

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
  }

  @override
  Future<void> setLocale(Locale? locale) async {
    state = state.copyWith(localeOverride: locale);
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

@widgetbook.UseCase(
  name: 'SettingsScreen',
  type: SettingsScreen,
  path: '[Features]/Settings',
)
Widget settingsUseCase(BuildContext context) {
  final isAuthenticated = context.knobs.boolean(
    label: 'Authenticated',
    initialValue: true,
  );

  final authState = isAuthenticated
      ? AuthState.authenticated(
          user: AuthenticatedUser(
            id: 'user-wb',
            handle: 'oscar',
            displayName: 'Oscar Álvarez',
            email: 'oscar@gastrogit.com',
            createdAt: DateTime.utc(2026, 10, 22),
          ),
        )
      : const AuthState.guest();

  return ProviderScope(
    overrides: [
      preferencesControllerProvider.overrideWith(
        () => _FakePreferencesController(),
      ),
      authControllerProvider.overrideWith(() => _FakeAuthController(authState)),
    ],
    child: const SettingsScreen(),
  );
}
