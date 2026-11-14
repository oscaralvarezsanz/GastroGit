import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class MockRecipesRepository extends Mock implements RecipesRepository {}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

void main() {
  late MockRecipesRepository mockRepo;

  final testUser = AuthenticatedUser(
    id: 'u1',
    handle: 'oscar',
    displayName: 'Oscar',
    createdAt: DateTime.utc(2026, 10, 1),
  );

  final recipePublic = RecipeSummary(
    id: 'rec-1',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Public recipe',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 20),
  );

  final recipePrivate = RecipeSummary(
    id: 'rec-2',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Salsa Especial',
    slug: 'salsa-especial',
    description: 'Private recipe',
    isPublic: false,
    createdAt: DateTime.utc(2026, 10, 21),
  );

  setUp(() {
    mockRepo = MockRecipesRepository();
  });

  group('MyRecipesScreen', () {
    testWidgets('guest user sees GuestPromptView', (tester) async {
      await tester.pumpGastro(
        const MyRecipesScreen(),
        overrides: [
          authControllerProvider.overrideWith(
            () => _TestAuthController(const AuthState.guest()),
          ),
          recipesRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );

      expect(find.byType(GuestPromptView), findsOneWidget);
      expect(find.byType(RecipeCard), findsNothing);
    });

    testWidgets(
      'authenticated user with recipes sees visibility badges and can filter',
      (tester) async {
        when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipePublic, recipePrivate],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );

        await tester.pumpGastro(
          const MyRecipesScreen(),
          overrides: [
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: testUser)),
            ),
            recipesRepositoryProvider.overrideWithValue(mockRepo),
          ],
        );

        // No AppBar; floating action button is visible
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('New recipe'), findsOneWidget);

        // Verify cards render with VisibilityBadge
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Salsa Especial'), findsOneWidget);
        expect(find.byType(VisibilityBadge), findsNWidgets(2));

        // Filter chips with counts
        expect(find.widgetWithText(GgChip, 'All (2)'), findsOneWidget);
        expect(find.widgetWithText(GgChip, 'Public (1)'), findsOneWidget);
        expect(find.widgetWithText(GgChip, 'Private (1)'), findsOneWidget);

        // Filter to Public only
        await tester.tap(find.widgetWithText(GgChip, 'Public (1)'));
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Salsa Especial'), findsNothing);

        // Filter to Private only
        await tester.tap(find.widgetWithText(GgChip, 'Private (1)'));
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsNothing);
        expect(find.text('Salsa Especial'), findsOneWidget);
      },
    );

    testWidgets(
      'authenticated user with 0 recipes sees empty state with new recipe action',
      (tester) async {
        when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
          (_) async =>
              const Ok(CursorPage(items: [], nextCursor: null, hasMore: false)),
        );

        await tester.pumpGastro(
          const MyRecipesScreen(),
          overrides: [
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: testUser)),
            ),
            recipesRepositoryProvider.overrideWithValue(mockRepo),
          ],
        );

        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(find.text('No recipes yet'), findsOneWidget);
        expect(find.text('New recipe'), findsWidgets);
      },
    );
  });
}
