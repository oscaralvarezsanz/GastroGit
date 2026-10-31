import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  final testUser = AuthenticatedUser(
    id: 'user-id-1',
    handle: 'oscar',
    displayName: 'Oscar',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  group('DeleteAccountScreen', () {
    testWidgets(
      'delete button disabled initially and when typing incorrect handle',
      (tester) async {
        await tester.pumpGastro(
          const DeleteAccountScreen(),
          overrides: [
            authControllerProvider.overrideWith(
              () => _FakeDeleteAuthController(
                AuthState.authenticated(user: testUser),
              ),
            ),
          ],
        );
        await tester.pumpAndSettle();

        final buttonFinder = find.widgetWithText(
          GgButton,
          'Permanently delete account',
        );
        expect(buttonFinder, findsOneWidget);

        final ggButton = tester.widget<GgButton>(buttonFinder);
        expect(ggButton.onPressed, isNull);

        // Type wrong handle
        await tester.enterText(find.byType(TextField), '@wrong');
        await tester.pumpAndSettle();

        final updatedButton = tester.widget<GgButton>(buttonFinder);
        expect(updatedButton.onPressed, isNull);
      },
    );

    testWidgets(
      'typing exact handle enables delete button and tapping executes delete',
      (tester) async {
        final fakeController = _FakeDeleteAuthController(
          AuthState.authenticated(user: testUser),
        );

        await tester.pumpGastro(
          const DeleteAccountScreen(),
          overrides: [
            authControllerProvider.overrideWith(() => fakeController),
          ],
        );
        await tester.pumpAndSettle();

        final buttonFinder = find.widgetWithText(
          GgButton,
          'Permanently delete account',
        );

        // Type exact handle with @
        await tester.enterText(find.byType(TextField), '@oscar');
        await tester.pumpAndSettle();

        final enabledButton = tester.widget<GgButton>(buttonFinder);
        expect(enabledButton.onPressed, isNotNull);

        await tester.tap(buttonFinder);
        await tester.pumpAndSettle();

        expect(fakeController.deleteAccountCalled, isTrue);
      },
    );
  });
}

class _FakeDeleteAuthController extends AuthController {
  _FakeDeleteAuthController(this._initialState);
  final AuthState _initialState;

  bool deleteAccountCalled = false;

  @override
  AuthState build() => _initialState;

  @override
  Future<void> deleteAccount() async {
    deleteAccountCalled = true;
    state = const AuthState.guest();
  }
}
