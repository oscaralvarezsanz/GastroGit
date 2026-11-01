import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.profileResult, this.recipes = const []});
  final Result<ChefProfile, AppFailure>? profileResult;
  final List<RecipeSummary> recipes;

  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async {
    return profileResult ??
        Ok(
          ChefProfile(
            id: 'u1',
            handle: 'oscar',
            displayName: 'Oscar',
            email: 'oscar@gastrogit.com',
            createdAt: DateTime(2026, 1, 1),
          ),
        );
  }

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async {
    return profileResult ??
        Ok(
          ChefProfile(
            id: 'u2',
            handle: handle,
            displayName: 'Chef $handle',
            createdAt: DateTime(2026, 1, 1),
          ),
        );
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async {
    return Ok(CursorPage(items: recipes, nextCursor: null, hasMore: false));
  }

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async {
    return Ok(CursorPage(items: recipes, nextCursor: null, hasMore: false));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildPublicProfileApp({
  required String handle,
  AuthState authState = const AuthState.guest(),
  Result<ChefProfile, AppFailure>? profileResult,
  List<RecipeSummary> recipes = const [],
}) {
  final router = GoRouter(
    initialLocation: AppRoutes.userProfile(handle),
    routes: [
      GoRoute(
        path: AppRoutes.userProfilePattern,
        builder: (context, state) {
          final h = state.pathParameters['handle'] ?? '';
          if (AppRoutes.isReservedHandle(h)) {
            return NotFoundScreen(path: state.uri.toString());
          }
          return PublicChefProfileScreen(handle: h);
        },
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) =>
            const Scaffold(body: Text('Settings Screen')),
      ),
      GoRoute(
        path: AppRoutes.newRecipe,
        builder: (context, state) =>
            const Scaffold(body: Text('New Recipe Screen')),
      ),
      GoRoute(
        path: AppRoutes.recipePattern,
        builder: (context, state) =>
            const Scaffold(body: Text('Recipe Detail Screen')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuthController(authState)),
      profileRepositoryProvider.overrideWithValue(
        _FakeProfileRepository(profileResult: profileResult, recipes: recipes),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  final samplePublicRecipes = [
    RecipeSummary(
      id: 'r1',
      ownerId: 'u2',
      ownerHandle: 'oscar',
      name: 'Carbonara Clásica',
      slug: 'carbonara-clasica',
      description: 'Classic roman pasta',
      isPublic: true,
      createdAt: DateTime(2026, 2, 1),
    ),
    RecipeSummary(
      id: 'r2',
      ownerId: 'u2',
      ownerHandle: 'oscar',
      name: 'Cacio e Pepe',
      slug: 'cacio-e-pepe',
      description: 'Cheese and pepper pasta',
      isPublic: true,
      createdAt: DateTime(2026, 2, 2),
    ),
  ];

  group('PublicChefProfileScreen', () {
    testWidgets(
      'navigating to /users/oscar renders Oscar profile header and public recipes',
      (tester) async {
        await tester.pumpWidget(
          _buildPublicProfileApp(handle: 'oscar', recipes: samplePublicRecipes),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.text('Chef oscar'), findsOneWidget);
        expect(find.byType(RecipeCard), findsNWidgets(2));
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Cacio e Pepe'), findsOneWidget);
        // Because guest, action buttons are hidden
        expect(find.byType(GgButton), findsNothing);
      },
    );

    testWidgets(
      'when authenticated as the same chef, action buttons are displayed',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u2',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          _buildPublicProfileApp(
            handle: 'oscar',
            authState: AuthState.authenticated(user: user),
            recipes: samplePublicRecipes,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.byType(GgButton), findsNWidgets(2));
        expect(find.text('New recipe'), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
      },
    );

    testWidgets(
      'when chef has 0 recipes, shows empty state with no new recipe button for other visitors',
      (tester) async {
        await tester.pumpWidget(
          _buildPublicProfileApp(handle: 'mario', recipes: const []),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(find.text('No public recipes yet'), findsOneWidget);
        expect(
          find.text('This chef hasn\'t published any recipes yet.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'when repository returns NotFoundFailure, renders NotFoundScreen',
      (tester) async {
        await tester.pumpWidget(
          _buildPublicProfileApp(
            handle: 'unknown-chef',
            profileResult: const Err(NotFoundFailure('Chef does not exist')),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NotFoundScreen), findsOneWidget);
      },
    );

    testWidgets('when handle is reserved, renders NotFoundScreen', (
      tester,
    ) async {
      await tester.pumpWidget(_buildPublicProfileApp(handle: 'admin'));
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundScreen), findsOneWidget);
    });
  });
}
