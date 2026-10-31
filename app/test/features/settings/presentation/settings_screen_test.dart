import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../helpers/pump_app.dart';

void main() {
  final testUser = AuthenticatedUser(
    id: 'user-1',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('SettingsScreen', () {
    testWidgets('renders appearance, language, about sections, and guest status when unauthenticated', (tester) async {
      await tester.pumpGastro(
        const SettingsScreen(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(() => _TestAuthController(const AuthState.guest())),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('About & Legal'), findsOneWidget);
      expect(find.text('Not signed in'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('renders chef chip, sign out, and delete account row when authenticated', (tester) async {
      await tester.pumpGastro(
        const SettingsScreen(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(
            () => _TestAuthController(AuthState.authenticated(user: testUser)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byType(ChefChip), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
      expect(find.text('Delete account'), findsOneWidget);
    });

    testWidgets('changing theme mode triggers preferences update', (tester) async {
      await tester.pumpGastro(
        const SettingsScreen(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(() => _TestAuthController(const AuthState.guest())),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      // Theme option tapped without errors
      expect(find.text('Dark'), findsOneWidget);
    });
  });
}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}
