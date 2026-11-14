@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';

import '../../../helpers/golden_scenarios.dart';

class _GoldenAuthController extends AuthController {
  _GoldenAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

void main() {
  final authenticatedState = AuthState.authenticated(
    user: AuthenticatedUser(
      id: 'u-gold',
      handle: 'oscar',
      displayName: 'Oscar',
      email: 'oscar@gastrogit.com',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );

  gastroGoldenGroup(
    'Legal & Public Account Deletion Screens',
    fileName: 'legal_screens',
    constraints: const BoxConstraints(maxWidth: 400, maxHeight: 760),
    [
      const GoldenScenario(
        name: 'PrivacyPolicyScreen',
        child: PrivacyPolicyScreen(),
      ),
      const GoldenScenario(
        name: 'TermsOfServiceScreen',
        child: TermsOfServiceScreen(),
      ),
      GoldenScenario(
        name: 'PublicAccountDeletionInfoScreen - Guest',
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => _GoldenAuthController(const AuthState.guest()),
            ),
          ],
          child: const PublicAccountDeletionInfoScreen(),
        ),
      ),
      GoldenScenario(
        name: 'PublicAccountDeletionInfoScreen - Authenticated',
        child: ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => _GoldenAuthController(authenticatedState),
            ),
          ],
          child: const PublicAccountDeletionInfoScreen(),
        ),
      ),
    ],
  );
}
