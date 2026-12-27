import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/app_router.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:gastrogit/features/moderation/domain/report_reason_view.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/settings/presentation/data_export_sheet.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/phase4_test_fixtures.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _FakeModerationRepository implements ModerationRepository {
  ClientPolicyModel policy = const ClientPolicyModel(
    apiVersion: '1.0.0',
    minSupportedAppVersion: '0.0.1',
    latestAppVersion: '1.0.0',
  );

  final List<ChefProfile> blocked = [];
  int reportCalls = 0;

  @override
  Future<Result<ClientPolicyModel, AppFailure>> getClientPolicy() async =>
      Ok(policy);

  @override
  Future<Result<void, AppFailure>> reportRecipe({
    required String ownerHandle,
    required String recipeSlug,
    required ReportReasonView reason,
    String? details,
  }) async {
    reportCalls++;
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> reportUserProfile({
    required String ownerHandle,
    required ReportReasonView reason,
    String? details,
  }) async {
    reportCalls++;
    return const Ok(null);
  }

  @override
  Future<Result<List<ChefProfile>, AppFailure>> listBlockedUsers() async =>
      Ok(List.unmodifiable(blocked));

  @override
  Future<Result<void, AppFailure>> blockUser(String handle) async {
    if (!blocked.any((u) => u.handle == handle)) {
      blocked.add(
        ChefProfile(
          id: 'usr-$handle',
          handle: handle,
          displayName: 'Chef $handle',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
    }
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> unblockUser(String handle) async {
    blocked.removeWhere((u) => u.handle == handle);
    return const Ok(null);
  }

  @override
  Future<Result<DataExportArchive, AppFailure>> exportMyData() async => Ok(
    DataExportArchive(
      exportedAt: DateTime.utc(2026, 11, 2),
      recipeCount: 1,
      commitCount: 2,
      formattedJson: '{"user":{"handle":"mario"}}',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;
  late SharedPreferences prefs;
  late FakeExploreRepository fakeExploreRepo;
  late FakeRecipesRepository fakeRecipesRepo;
  late FakeBranchesRepository fakeBranchesRepo;
  late FakeCommitsRepository fakeCommitsRepo;
  late FakeProfileRepository fakeProfileRepo;
  late _FakeModerationRepository fakeModerationRepo;

  setUp(() async {
    mockAuthRepo = _MockAuthRepository();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    fakeExploreRepo = FakeExploreRepository();
    fakeRecipesRepo = FakeRecipesRepository();
    fakeBranchesRepo = FakeBranchesRepository();
    fakeCommitsRepo = FakeCommitsRepository();
    fakeProfileRepo = FakeProfileRepository();
    fakeModerationRepo = _FakeModerationRepository();

    when(
      () => mockAuthRepo.restoreSession(),
    ).thenAnswer((_) async => const AuthState.guest());
    when(() => mockAuthRepo.deleteAccount()).thenAnswer((_) async {});
  });

  Widget buildApp({
    String? initialRoute,
    List<Override> extraOverrides = const [],
  }) {
    var initialNavigated = false;

    return ProviderScope(
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
            appVersion: '1.0.0',
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
        exploreRepositoryProvider.overrideWithValue(fakeExploreRepo),
        recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        branchesRepositoryProvider.overrideWithValue(fakeBranchesRepo),
        commitsRepositoryProvider.overrideWithValue(fakeCommitsRepo),
        profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
        moderationRepositoryProvider.overrideWithValue(fakeModerationRepo),
        ...extraOverrides,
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
            locale: preferences.localeOverride ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          );
        },
      ),
    );
  }

  group('Phase 5 End-to-End Hardening Journeys', () {
    testWidgets(
      '1. Version gate blocks on minSupportedAppVersion > appVersion and recovers on retry',
      (tester) async {
        fakeModerationRepo.policy = const ClientPolicyModel(
          apiVersion: '1.0.0',
          minSupportedAppVersion: '9.0.0',
          latestAppVersion: '9.0.0',
        );

        await tester.pumpWidget(buildApp(initialRoute: AppRoutes.explore));
        await tester.pumpAndSettle();

        expect(find.byType(ForceUpdateScreen), findsOneWidget);

        fakeModerationRepo.policy = const ClientPolicyModel(
          apiVersion: '1.0.0',
          minSupportedAppVersion: '1.0.0',
          latestAppVersion: '1.0.0',
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ForceUpdateScreen)),
        );
        await container.read(clientPolicyControllerProvider.notifier).retry();
        await tester.pumpAndSettle();

        expect(find.byType(ForceUpdateScreen), findsNothing);
      },
    );

    testWidgets(
      '2. Guest navigates public /privacy, /terms, and /account-deletion routes',
      (tester) async {
        await tester.pumpWidget(buildApp(initialRoute: AppRoutes.privacy));
        await tester.pumpAndSettle();
        expect(find.byType(PrivacyPolicyScreen), findsOneWidget);

        final router = ProviderScope.containerOf(
          tester.element(find.byType(PrivacyPolicyScreen)),
        ).read(appRouterProvider);

        router.go(AppRoutes.terms);
        await tester.pumpAndSettle();
        expect(find.byType(TermsOfServiceScreen), findsOneWidget);

        router.go(AppRoutes.accountDeletion);
        await tester.pumpAndSettle();
        expect(find.byType(PublicAccountDeletionInfoScreen), findsOneWidget);
      },
    );

    testWidgets(
      '3. Authenticated chef reports recipe, blocks/unblocks chef, exports GDPR data, and deletes account',
      (tester) async {
        when(() => mockAuthRepo.restoreSession()).thenAnswer(
          (_) async => AuthState.authenticated(
            user: AuthenticatedUser(
              id: 'usr-mario',
              handle: 'mario',
              displayName: 'Chef Mario',
              createdAt: DateTime.utc(2026, 1, 1),
            ),
          ),
        );

        await tester.pumpWidget(buildApp(initialRoute: AppRoutes.settings));
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        );
        final router = container.read(appRouterProvider);

        // Open ReportRecipeSheet via recipe detail route
        router.go(AppRoutes.recipe('oscar', 'carbonara-clasica'));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Report recipe'));
        await tester.pumpAndSettle();
        expect(find.byType(ReportRecipeSheet), findsOneWidget);

        await tester.tap(find.text('Inappropriate or offensive content'));
        await tester.pump();
        await tester.tap(find.text('Submit report'));
        await tester.pumpAndSettle();
        expect(fakeModerationRepo.reportCalls, 1);

        // Block & unblock via repository + BlockedChefsScreen
        await fakeModerationRepo.blockUser('oscar');
        router.go(AppRoutes.blockedUsers);
        await tester.pumpAndSettle();
        expect(find.byType(BlockedChefsScreen), findsOneWidget);
        expect(find.textContaining('oscar'), findsWidgets);

        await tester.tap(find.text('Unblock'));
        await tester.pumpAndSettle();
        expect(fakeModerationRepo.blocked, isEmpty);

        // Export GDPR data in Settings
        router.go(AppRoutes.settings);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Export my data (JSON)'),
          200,
        );
        await tester.tap(find.text('Export my data (JSON)'));
        await tester.pumpAndSettle();
        expect(find.byType(DataExportSheet), findsOneWidget);

        // Close sheet and navigate to /account-deletion -> /settings/delete-account
        Navigator.of(tester.element(find.byType(DataExportSheet))).pop();
        await tester.pumpAndSettle();

        router.go(AppRoutes.accountDeletion);
        await tester.pumpAndSettle();
        expect(find.byType(PublicAccountDeletionInfoScreen), findsOneWidget);

        await tester.tap(find.text('Proceed to Delete Account'));
        await tester.pumpAndSettle();
        expect(find.byType(DeleteAccountScreen), findsOneWidget);
      },
    );
  });
}
