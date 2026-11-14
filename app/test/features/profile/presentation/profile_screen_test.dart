import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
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
  _FakeProfileRepository({this.profile, this.recipes = const []});
  final ChefProfile? profile;
  final List<RecipeSummary> recipes;

  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async {
    return Ok(
      profile ??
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
    return Ok(
      ChefProfile(
        id: 'u1',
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

Widget _buildProfileScreenApp({
  required AuthState authState,
  ChefProfile? profile,
  List<RecipeSummary> recipes = const [],
  GoRouter? router,
}) {
  final testRouter =
      router ??
      GoRouter(
        initialLocation: AppRoutes.profile,
        routes: [
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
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
        ],
      );

  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuthController(authState)),
      profileRepositoryProvider.overrideWithValue(
        _FakeProfileRepository(profile: profile, recipes: recipes),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: testRouter,
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  final sampleRecipes = [
    RecipeSummary(
      id: 'r1',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Carbonara Clásica',
      slug: 'carbonara-clasica',
      description: 'Classic roman pasta',
      isPublic: true,
      createdAt: DateTime(2026, 2, 1),
    ),
    RecipeSummary(
      id: 'r2',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Secret Cacio e Pepe',
      slug: 'secret-cacio-e-pepe',
      description: 'Private family recipe',
      isPublic: false,
      createdAt: DateTime(2026, 2, 2),
    ),
  ];

  group('ProfileScreen', () {
    testWidgets(
      'guest sees GuestPromptView and can navigate to Settings via AppBar',
      (tester) async {
        await tester.pumpWidget(
          _buildProfileScreenApp(authState: const AuthState.guest()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(GuestPromptView), findsOneWidget);
        expect(find.text('Your Cook Profile'), findsOneWidget);

        final settingsButton = find.byTooltip('Settings');
        expect(settingsButton, findsOneWidget);

        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        expect(find.text('Settings Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'authenticated user sees ChefProfileHeader, recipe cards with visibility, and filter chips',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          _buildProfileScreenApp(
            authState: AuthState.authenticated(user: user),
            recipes: sampleRecipes,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.text('Oscar'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ChefProfileHeader),
            matching: find.text('@oscar'),
          ),
          findsOneWidget,
        );

        expect(find.byType(RecipeCard), findsNWidgets(2));
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Secret Cacio e Pepe'), findsOneWidget);

        // Visibility chips
        expect(find.text('All (2)'), findsOneWidget);
        expect(find.text('Public (1)'), findsOneWidget);
        expect(find.text('Private (1)'), findsOneWidget);

        // Filtering
        await tester.tap(find.text('Public (1)'));
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Secret Cacio e Pepe'), findsNothing);
      },
    );

    testWidgets(
      'authenticated user with 0 recipes sees empty state with New Recipe action',
      (tester) async {
        final user = AuthenticatedUser(
          id: 'u1',
          handle: 'oscar',
          displayName: 'Oscar',
          createdAt: DateTime(2026, 1, 1),
        );

        await tester.pumpWidget(
          _buildProfileScreenApp(
            authState: AuthState.authenticated(user: user),
            recipes: const [],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ChefProfileHeader), findsOneWidget);
        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(find.text('No recipes yet'), findsOneWidget);
      },
    );
  });
}
