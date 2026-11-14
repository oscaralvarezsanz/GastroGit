import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

@widgetbook.UseCase(
  name: 'PrivacyPolicyScreen',
  type: PrivacyPolicyScreen,
  path: '[Features]/Legal',
)
Widget privacyPolicyUseCase(BuildContext context) {
  return const PrivacyPolicyScreen();
}

@widgetbook.UseCase(
  name: 'TermsOfServiceScreen',
  type: TermsOfServiceScreen,
  path: '[Features]/Legal',
)
Widget termsOfServiceUseCase(BuildContext context) {
  return const TermsOfServiceScreen();
}

@widgetbook.UseCase(
  name: 'PublicAccountDeletionInfoScreen',
  type: PublicAccountDeletionInfoScreen,
  path: '[Features]/Legal',
)
Widget accountDeletionInfoUseCase(BuildContext context) {
  final isAuthenticated = context.knobs.boolean(
    label: 'Authenticated',
    initialValue: false,
  );
  final authState = isAuthenticated
      ? AuthState.authenticated(
          user: AuthenticatedUser(
            id: 'u-wb',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        )
      : const AuthState.guest();

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuthController(authState)),
    ],
    child: const PublicAccountDeletionInfoScreen(),
  );
}
