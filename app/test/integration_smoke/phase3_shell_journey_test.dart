import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/app_router.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _FakeExploreRepository implements ExploreRepository {
  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> exploreRecipes({
    String? query,
    String? cursor,
    int? limit,
  }) async {
    return const Ok(CursorPage(items: [], nextCursor: null, hasMore: false));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;
  late SharedPreferences prefs;

  setUp(() async {
    mockAuthRepo = _MockAuthRepository();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    when(
      () => mockAuthRepo.restoreSession(),
    ).thenAnswer((_) async => const AuthState.guest());
  });

  Widget buildApp({String? initialRoute}) {
    var initialNavigated = false;

    return ProviderScope(
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
        exploreRepositoryProvider.overrideWithValue(_FakeExploreRepository()),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final router = ref.watch(appRouterProvider);
          final preferences = ref.watch(preferencesControllerProvider);

          if (initialRoute != null && !initialNavigated) {
            initialNavigated = true;
            router.go(initialRoute);
          }

          return MaterialApp.router(
            theme: GastroTheme.light(),
            darkTheme: GastroTheme.dark(),
            themeMode: preferences.themeMode,
            locale: preferences.localeOverride,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          );
        },
      ),
    );
  }

  group('Phase 3 Shell & Journey Integration Smoke Test', () {
    testWidgets(
      'Full smoke flow: Welcome -> Guest Browse -> Sign Up -> Settings (Theme/Lang) -> Delete Account -> Welcome',
      (tester) async {
        final testUser = AuthenticatedUser(
          id: 'user-1',
          handle: 'mario',
          displayName: 'Chef Mario',
          email: 'mario@example.com',
          createdAt: DateTime(2026, 1, 1),
        );

        when(
          () => mockAuthRepo.signUp(
            handle: 'mario',
            displayName: 'Chef Mario',
            password: 'password123',
          ),
        ).thenAnswer((_) async => testUser);

        when(() => mockAuthRepo.deleteAccount()).thenAnswer((_) async {});

        // 1. Launch App at /welcome
        await tester.pumpWidget(buildApp(initialRoute: AppRoutes.welcome));
        await tester.pumpAndSettle();

        // Verify on WelcomeScreen
        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(find.text('Version your recipes like code.'), findsOneWidget);

        // 2. Click "Browse as guest"
        final guestButton = find.widgetWithText(GgButton, 'Browse as guest');
        expect(guestButton, findsOneWidget);
        await tester.tap(guestButton);
        await tester.pumpAndSettle();

        // Verify navigated to /explore within AdaptiveScaffold
        expect(find.byType(AdaptiveScaffold), findsOneWidget);
        expect(find.byType(ExploreScreen), findsOneWidget);

        // 3. Navigate to Sign Up flow (/sign-up)
        final container = ProviderScope.containerOf(
          tester.element(find.byType(AdaptiveScaffold)),
        );
        container.read(appRouterProvider).go(AppRoutes.signUp);
        await tester.pumpAndSettle();

        expect(find.byType(SignUpScreen), findsOneWidget);

        // Fill in registration form
        final textFields = find.byType(TextField);
        expect(textFields, findsNWidgets(3));
        await tester.enterText(textFields.at(0), 'mario');
        await tester.enterText(textFields.at(1), 'Chef Mario');
        await tester.enterText(textFields.at(2), 'password123');
        await tester.pump();

        // Submit form
        final submitButton = find.widgetWithText(GgButton, 'Create account');
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        verify(
          () => mockAuthRepo.signUp(
            handle: 'mario',
            displayName: 'Chef Mario',
            password: 'password123',
          ),
        ).called(1);

        // 4. Navigate to Settings screen (/settings)
        container.read(appRouterProvider).go(AppRoutes.settings);
        await tester.pumpAndSettle();

        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('Chef Mario'), findsOneWidget);
        expect(find.text('Sign out'), findsOneWidget);

        // Verify Preferences Theme change: select Dark Theme
        final darkRadio = find.widgetWithText(RadioListTile<ThemeMode>, 'Dark');
        expect(darkRadio, findsOneWidget);
        await tester.tap(darkRadio);
        await tester.pumpAndSettle();

        expect(
          container.read(preferencesControllerProvider).themeMode,
          ThemeMode.dark,
        );

        // Verify Preferences Language change: select Spanish
        final esRadio = find.widgetWithText(RadioListTile<String?>, 'Español');
        expect(esRadio, findsOneWidget);
        await tester.ensureVisible(esRadio);
        await tester.pumpAndSettle();
        await tester.tap(esRadio);
        await tester.pumpAndSettle();

        expect(
          container.read(preferencesControllerProvider).localeOverride,
          const Locale('es'),
        );

        // 5. Navigate to Delete Account screen
        final deleteAccountRow = find.text('Eliminar cuenta');
        expect(deleteAccountRow, findsOneWidget);
        await tester.ensureVisible(deleteAccountRow);
        await tester.pumpAndSettle();
        await tester.tap(deleteAccountRow);
        await tester.pumpAndSettle();

        expect(find.byType(DeleteAccountScreen), findsOneWidget);

        // Initially destructive button is disabled
        final confirmDeleteBtn = find.widgetWithText(
          GgButton,
          'Eliminar cuenta permanentemente',
        );
        expect(confirmDeleteBtn, findsOneWidget);
        final initialButtonWidget = tester.widget<GgButton>(confirmDeleteBtn);
        expect(initialButtonWidget.onPressed, isNull);

        // Type handle 'mario' in confirmation field
        final handleField = find.byType(GgTextField);
        await tester.ensureVisible(handleField);
        await tester.pumpAndSettle();
        await tester.enterText(handleField, 'mario');
        await tester.pumpAndSettle();

        // Destructive button is now enabled
        final enabledButtonWidget = tester.widget<GgButton>(confirmDeleteBtn);
        expect(enabledButtonWidget.onPressed, isNotNull);

        // Tap confirm delete
        await tester.ensureVisible(confirmDeleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmDeleteBtn);
        await tester.pumpAndSettle();

        verify(() => mockAuthRepo.deleteAccount()).called(1);

        // 6. User is redirected back to WelcomeScreen
        expect(find.byType(WelcomeScreen), findsOneWidget);
      },
    );
  });
}
