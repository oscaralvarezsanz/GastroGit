import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/routing/app_router.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _CompatiblePolicyController extends ClientPolicyController {
  @override
  Future<ClientCompatibilityState> build() async =>
      const ClientCompatibilityState.compatible();
}

void main() {
  Widget buildRoutedApp(AuthState authState, String initialRoute) {
    var didNavigate = false;
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _TestAuthController(authState),
        ),
        clientPolicyControllerProvider.overrideWith(
          () => _CompatiblePolicyController(),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final router = ref.watch(appRouterProvider);
          if (!didNavigate) {
            didNavigate = true;
            router.go(initialRoute);
          }
          return MaterialApp.router(
            routerConfig: router,
            theme: GastroTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }

  testWidgets('guest can access /privacy, /terms, and /account-deletion', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildRoutedApp(const AuthState.guest(), AppRoutes.privacy),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.textContaining('EXIF metadata stripped'), findsOneWidget);
    expect(find.textContaining('encrypted in transit'), findsOneWidget);
    expect(
      find.textContaining('deleted when you delete your account'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      buildRoutedApp(const AuthState.guest(), AppRoutes.terms),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TermsOfServiceScreen), findsOneWidget);

    await tester.pumpWidget(
      buildRoutedApp(const AuthState.guest(), AppRoutes.accountDeletion),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PublicAccountDeletionInfoScreen), findsOneWidget);
  });

  testWidgets('guest CTA on /account-deletion navigates to sign-in with from', (
    tester,
  ) async {
    var didNavigate = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _TestAuthController(const AuthState.guest()),
          ),
          clientPolicyControllerProvider.overrideWith(
            () => _CompatiblePolicyController(),
          ),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final router = ref.watch(appRouterProvider);
            if (!didNavigate) {
              didNavigate = true;
              router.go(AppRoutes.accountDeletion);
            }
            return MaterialApp.router(
              routerConfig: router,
              theme: GastroTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cta = find.text('Sign in to Delete Your Account');
    expect(cta, findsOneWidget);
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await tester.pumpAndSettle();

    final signIn = tester.widget<SignInScreen>(find.byType(SignInScreen));
    expect(signIn.from, '/settings/delete-account');
  });

  testWidgets(
    'authenticated CTA on /account-deletion navigates to /settings/delete-account',
    (tester) async {
      var didNavigate = false;
      final authState = AuthState.authenticated(
        user: AuthenticatedUser(
          id: 'u-1',
          handle: 'oscar',
          displayName: 'Oscar',
          email: 'oscar@gastrogit.com',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(
              () => _TestAuthController(authState),
            ),
            clientPolicyControllerProvider.overrideWith(
              () => _CompatiblePolicyController(),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final router = ref.watch(appRouterProvider);
              if (!didNavigate) {
                didNavigate = true;
                router.go(AppRoutes.accountDeletion);
              }
              return MaterialApp.router(
                routerConfig: router,
                theme: GastroTheme.light(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cta = find.text('Proceed to Delete Account');
      expect(cta, findsOneWidget);
      await tester.ensureVisible(cta);
      await tester.pumpAndSettle();
      await tester.tap(cta);
      await tester.pumpAndSettle();

      expect(find.byType(DeleteAccountScreen), findsOneWidget);
    },
  );
}
