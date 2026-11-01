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
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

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

class _FakeRecipesRepository implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listMyRecipes) {
      return Future.value(
        const Ok<CursorPage<RecipeSummary>, AppFailure>(
          CursorPage<RecipeSummary>(
            items: [],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );
    }
    if (invocation.memberName == #getRecipe) {
      return Future.value(
        Ok<RecipeDetail, AppFailure>(
          RecipeDetail(
            summary: RecipeSummary(
              id: 'rec-1',
              ownerId: 'u1',
              ownerHandle: 'oscar',
              name: 'Carbonara Clásica',
              slug: 'carbonara-clasica',
              isPublic: true,
              createdAt: DateTime(2026),
            ),
            defaultBranchName: 'main',
            headCommit: CommitView(
              hash: 'a3f8a80',
              message: 'initial',
              authorHandle: 'oscar',
              createdAt: DateTime(2026),
            ),
          ),
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

class _FakeBranchesRepository implements BranchesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listBranches) {
      return Future.value(
        const Ok<List<BranchView>, AppFailure>([
          BranchView(name: 'main', isDefault: true),
        ]),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

class _FakeCommitsRepository implements CommitsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecipeHistory) {
      return Future.value(
        Ok<CommitHistoryPage, AppFailure>(
          CommitHistoryPage(
            commits: [
              CommitSummaryItem(
                id: 'c1',
                hash: 'a3f8a80',
                message: 'initial commit',
                headline: 'initial commit',
                createdAt: DateTime(2026),
              ),
            ],
            branches: const [
              BranchView(name: 'main', isDefault: true, headCommitId: 'c1'),
            ],
            hasMore: false,
          ),
        ),
      );
    }
    if (invocation.memberName == #getCommit) {
      return Future.value(
        Ok<CommitDetail, AppFailure>(
          CommitDetail(
            id: 'c1',
            recipeId: 'rec-1',
            authorId: 'u1',
            hash: 'a3f8a80',
            rawMessage: 'initial commit',
            headline: 'initial commit',
            snapshot: const RecipeSnapshotView(
              ingredients: [],
              steps: [],
              metadata: CookingMetadataView(servings: 4, difficulty: 'easy'),
            ),
            createdAt: DateTime(2026),
          ),
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

late SharedPreferences _prefs;

Widget createRouterTestApp({
  AuthState authState = const AuthState.guest(),
  String? initialRoute,
}) {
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
      sharedPreferencesProvider.overrideWithValue(_prefs),
      authControllerProvider.overrideWith(() => _TestAuthController(authState)),
      exploreRepositoryProvider.overrideWithValue(_FakeExploreRepository()),
      recipesRepositoryProvider.overrideWithValue(_FakeRecipesRepository()),
      branchesRepositoryProvider.overrideWithValue(_FakeBranchesRepository()),
      commitsRepositoryProvider.overrideWithValue(_FakeCommitsRepository()),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final router = ref.watch(appRouterProvider);
        if (initialRoute != null) {
          router.go(initialRoute);
        }
        return MaterialApp.router(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );
      },
    ),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  group('AppRouter Navigation & Deep Links', () {
    testWidgets('navigating to / lands on /explore and renders shell', (
      tester,
    ) async {
      await tester.pumpWidget(createRouterTestApp(initialRoute: '/'));
      await tester.pumpAndSettle();

      expect(find.byType(AdaptiveScaffold), findsOneWidget);
      expect(find.byType(ExploreScreen), findsOneWidget);
    });

    testWidgets(
      'deep link /oscar/carbonara-clasica/commits/a3f8a80 resolves commit detail',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            initialRoute: '/oscar/carbonara-clasica/commits/a3f8a80',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CommitDetailScreen), findsOneWidget);
        final commitScreen = tester.widget<CommitDetailScreen>(
          find.byType(CommitDetailScreen),
        );
        expect(commitScreen.owner, 'oscar');
        expect(commitScreen.slug, 'carbonara-clasica');
        expect(commitScreen.hash, 'a3f8a80');
        expect(find.text('#a3f8a80'), findsOneWidget);
      },
    );

    testWidgets(
      'branch with slash /oscar/carbonara-clasica/tree/exp%2Fmore-pepper decodes branch parameter',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            initialRoute: '/oscar/carbonara-clasica/tree/exp%2Fmore-pepper',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RecipeDetailScreen), findsOneWidget);
        final recipeScreen = tester.widget<RecipeDetailScreen>(
          find.byType(RecipeDetailScreen),
        );
        expect(recipeScreen.owner, 'oscar');
        expect(recipeScreen.slug, 'carbonara-clasica');
        expect(recipeScreen.branch, 'exp/more-pepper');
      },
    );

    testWidgets(
      'invalid percent-encoding in branch deep link renders NotFoundScreen without throwing',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            initialRoute: '/oscar/carbonara-clasica/tree/invalid%ZZ',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsOneWidget);
      },
    );

    testWidgets(
      'history deep link /oscar/carbonara-clasica/history?branch=exp%2Fmore-pepper resolves branch without double-decode error',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            initialRoute:
                '/oscar/carbonara-clasica/history?branch=exp%2Fmore-pepper',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RecipeHistoryScreen), findsOneWidget);
        final historyScreen = tester.widget<RecipeHistoryScreen>(
          find.byType(RecipeHistoryScreen),
        );
        expect(historyScreen.branch, 'exp/more-pepper');
      },
    );

    testWidgets('external open redirect in ?from= is sanitized to /explore', (
      tester,
    ) async {
      await tester.pumpWidget(
        createRouterTestApp(
          authState: AuthState.authenticated(
            user: AuthenticatedUser(
              id: 'test-1',
              handle: 'oscar',
              createdAt: DateTime(2026),
            ),
          ),
          initialRoute: '/sign-in?from=https%3A%2F%2Fevil.com',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExploreScreen), findsOneWidget);
    });

    testWidgets(
      'auth initializing state prevents unauthenticated access to /settings/delete-account',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.initializing(),
            initialRoute: AppRoutes.deleteAccount,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets('navigating to /welcome renders WelcomeScreen', (tester) async {
      await tester.pumpWidget(
        createRouterTestApp(initialRoute: AppRoutes.welcome),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('navigating to /sign-up renders SignUpScreen', (tester) async {
      await tester.pumpWidget(
        createRouterTestApp(initialRoute: AppRoutes.signUp),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SignUpScreen), findsOneWidget);
    });

    testWidgets('navigating to /settings renders SettingsScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        createRouterTestApp(initialRoute: AppRoutes.settings),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('unknown path /unknown/path/xyz renders NotFoundScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        createRouterTestApp(initialRoute: '/unknown/path/xyz'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundScreen), findsOneWidget);
    });

    testWidgets('reserved handle /admin/foo renders NotFoundScreen (404)', (
      tester,
    ) async {
      await tester.pumpWidget(createRouterTestApp(initialRoute: '/admin/foo'));
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundScreen), findsOneWidget);
    });

    testWidgets(
      'invalid commit hash /oscar/carbonara-clasica/commits/not-hex-123 renders NotFoundScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            initialRoute: '/oscar/carbonara-clasica/commits/not-hex-123',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsOneWidget);
      },
    );

    testWidgets(
      'guest visiting /me/recipes sees GuestPromptView and tapping Sign in navigates to /sign-in?from=...',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: AppRoutes.myRecipes,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MyRecipesScreen), findsOneWidget);
        expect(find.byType(GuestPromptView), findsOneWidget);

        final signInButton = find.text('Sign in');
        await tester.tap(signInButton);
        await tester.pumpAndSettle();

        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      'signed-in user visiting /sign-in?from=%2Fme%2Frecipes redirects to /me/recipes',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-1',
                handle: 'oscar',
                createdAt: DateTime(2026),
              ),
            ),
            initialRoute: '/sign-in?from=%2Fme%2Frecipes',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MyRecipesScreen), findsOneWidget);
        expect(find.byType(GuestPromptView), findsNothing);
      },
    );

    testWidgets(
      'guest visiting /settings/delete-account redirects to /sign-in?from=...',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: AppRoutes.deleteAccount,
          ),
        );
        await tester.pumpAndSettle();

        // Guest is redirected to /sign-in?from=%2Fsettings%2Fdelete-account
        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      'guest visiting /recipes/new redirects to /sign-in?from=%2Frecipes%2Fnew',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: AppRoutes.newRecipe,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      'authenticated user visiting /recipes/new renders RecipeEditorScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-1',
                handle: 'oscar',
                createdAt: DateTime(2026),
              ),
            ),
            initialRoute: AppRoutes.newRecipe,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RecipeEditorScreen), findsOneWidget);
        expect(find.text('New Recipe'), findsOneWidget);
      },
    );

    testWidgets(
      'guest visiting /oscar/carbonara-clasica/edit redirects to sign-in',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: '/oscar/carbonara-clasica/edit',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SignInScreen), findsOneWidget);
      },
    );

    testWidgets(
      'authenticated user visiting /oscar/carbonara-clasica/edit renders RecipeEditorScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-1',
                handle: 'oscar',
                createdAt: DateTime(2026),
              ),
            ),
            initialRoute: '/oscar/carbonara-clasica/edit?branch=exp%2Fpepper',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(RecipeEditorScreen), findsOneWidget);
        expect(find.text('Edit Recipe'), findsOneWidget);
      },
    );

    testWidgets(
      'reserved handle in /admin/carbonara-clasica/edit renders NotFoundScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-1',
                handle: 'oscar',
                createdAt: DateTime(2026),
              ),
            ),
            initialRoute: '/admin/carbonara-clasica/edit',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsOneWidget);
      },
    );

    testWidgets(
      'navigating to /users/oscar renders PublicChefProfileScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: AppRoutes.userProfile('oscar'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PublicChefProfileScreen), findsOneWidget);
      },
    );

    testWidgets(
      'reserved handle in /users/admin renders NotFoundScreen',
      (tester) async {
        await tester.pumpWidget(
          createRouterTestApp(
            authState: const AuthState.guest(),
            initialRoute: '/users/admin',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsOneWidget);
      },
    );
  });
}
