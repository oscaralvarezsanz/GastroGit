import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _FakeDeleteAuthController extends AuthController {
  _FakeDeleteAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;

  @override
  Future<void> deleteAccount() async {
    state = const AuthState.guest();
  }
}

@widgetbook.UseCase(
  name: 'DeleteAccountScreen',
  type: DeleteAccountScreen,
  path: '[Features]/Settings',
)
Widget deleteAccountUseCase(BuildContext context) {
  final user = AuthenticatedUser(
    id: 'user-wb',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(
        () => _FakeDeleteAuthController(AuthState.authenticated(user: user)),
      ),
    ],
    child: const DeleteAccountScreen(),
  );
}
