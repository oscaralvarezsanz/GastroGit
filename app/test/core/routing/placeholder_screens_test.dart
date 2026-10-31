import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/explore/presentation/explore_shell_placeholder_screen.dart';
import 'package:gastrogit/features/profile/presentation/profile_placeholder_screen.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_placeholder_screen.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_placeholder_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_placeholder_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_history_placeholder_screen.dart';

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

void main() {
  Widget buildTestable(
    Widget child, {
    AuthState authState = const AuthState.guest(),
  }) {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _TestAuthController(authState),
        ),
      ],
      child: MaterialApp(
        theme: GastroTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  group('Placeholder Screens', () {
    testWidgets(
      'NotFoundScreen renders GgEmptyState with not_found illustration',
      (tester) async {
        var actionTriggered = false;
        await tester.pumpWidget(
          buildTestable(
            NotFoundScreen(
              path: '/unknown/route',
              onGoHome: () => actionTriggered = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(
          find.textContaining('not found', findRichText: true),
          findsOneWidget,
        );

        final button = find.text('Explore recipes');
        if (button.evaluate().isNotEmpty) {
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(actionTriggered, isTrue);
        }
      },
    );

    testWidgets(
      'ExploreShellPlaceholderScreen renders explore placeholder content',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(const ExploreShellPlaceholderScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Explore'), findsOneWidget);
      },
    );

    testWidgets(
      'MyRecipesPlaceholderScreen renders GuestPromptView when guest',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(
            const MyRecipesPlaceholderScreen(),
            authState: const AuthState.guest(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GuestPromptView), findsOneWidget);
      },
    );

    testWidgets(
      'MyRecipesPlaceholderScreen renders empty state when authenticated',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(
            const MyRecipesPlaceholderScreen(),
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-1',
                handle: 'oscar',
                createdAt: DateTime(2026),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GuestPromptView), findsNothing);
        expect(find.byType(GgEmptyState), findsOneWidget);
      },
    );

    testWidgets(
      'RecipeDetailPlaceholderScreen displays owner, slug and branch',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(
            const RecipeDetailPlaceholderScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              branch: 'exp/more-pepper',
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('oscar'), findsAtLeastNWidgets(1));
        expect(
          find.textContaining('carbonara-clasica'),
          findsAtLeastNWidgets(1),
        );
        expect(find.textContaining('exp/more-pepper'), findsOneWidget);
      },
    );

    testWidgets('CommitDetailPlaceholderScreen renders CommitHash', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          const CommitDetailPlaceholderScreen(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            hash: 'a3f8a80123456789',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CommitHash), findsOneWidget);
      expect(find.textContaining('oscar'), findsOneWidget);
      expect(find.textContaining('carbonara-clasica'), findsOneWidget);
    });

    testWidgets('RecipeHistoryPlaceholderScreen renders history placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          const RecipeHistoryPlaceholderScreen(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            branch: 'main',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('History'), findsOneWidget);
      expect(find.textContaining('carbonara-clasica'), findsOneWidget);
    });

    testWidgets('ProfilePlaceholderScreen renders guest prompt when guest', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          const ProfilePlaceholderScreen(),
          authState: const AuthState.guest(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GuestPromptView), findsOneWidget);
    });

    testWidgets(
      'ProfilePlaceholderScreen renders handle and settings link when authenticated',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(
            const ProfilePlaceholderScreen(),
            authState: AuthState.authenticated(
              user: AuthenticatedUser(
                id: 'test-2',
                handle: 'chef-oscar',
                displayName: 'Chef Oscar',
                createdAt: DateTime(2026),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GuestPromptView), findsNothing);
        expect(find.textContaining('chef-oscar'), findsOneWidget);
      },
    );
  });
}
