import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/layout/two_pane_layout.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_controller.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/timeline_commit_row.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:mocktail/mocktail.dart';

class MockCommitsRepository extends Mock implements CommitsRepository {}

void main() {
  group('RecipeHistoryScreen', () {
    late MockCommitsRepository mockCommitsRepo;

    const baseSnapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 100, unitCode: 'g'),
        ),
      ],
      steps: [
        StepView(
          id: 's1',
          number: 1,
          instruction: 'Crisp guanciale in skillet',
        ),
      ],
      metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
    );

    const modifiedSnapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 150, unitCode: 'g'),
        ),
      ],
      steps: [
        StepView(
          id: 's1',
          number: 1,
          instruction: 'Crisp guanciale gently in skillet',
        ),
      ],
      metadata: CookingMetadataView(servings: 2, difficulty: 'medium'),
    );

    final commitDetailC1 = CommitDetail(
      id: 'c-1',
      recipeId: 'rec-1',
      authorId: 'user-1',
      hash: 'hash-c1',
      rawMessage: 'Authentic Carbonara',
      headline: 'Authentic Carbonara',
      snapshot: baseSnapshot,
      createdAt: DateTime(2026, 1, 1),
    );

    final commitDetailC2 = CommitDetail(
      id: 'c-2',
      recipeId: 'rec-1',
      authorId: 'user-1',
      parentId: 'c-1',
      hash: 'hash-c2',
      rawMessage: 'Crisp guanciale to 150g — Why: Better fat rendering',
      headline: 'Crisp guanciale to 150g',
      tastingNote: 'Better fat rendering',
      snapshot: modifiedSnapshot,
      createdAt: DateTime(2026, 1, 2),
    );

    final c1 = CommitSummaryItem(
      id: 'c-1',
      hash: 'hash-c1',
      message: 'Authentic Carbonara',
      headline: 'Authentic Carbonara',
      authorHandle: 'oscar',
      createdAt: DateTime(2026, 1, 1),
    );

    final c2 = CommitSummaryItem(
      id: 'c-2',
      hash: 'hash-c2',
      message: 'Crisp guanciale to 150g — Why: Better fat rendering',
      headline: 'Crisp guanciale to 150g',
      tastingNote: 'Better fat rendering',
      authorHandle: 'oscar',
      parentId: 'c-1',
      createdAt: DateTime(2026, 1, 2),
    );

    final c3 = CommitSummaryItem(
      id: 'c-3',
      hash: 'hash-c3',
      message: 'More black pepper',
      headline: 'More black pepper',
      authorHandle: 'oscar',
      parentId: 'c-1',
      createdAt: DateTime(2026, 1, 3),
    );

    final branches = const [
      BranchView(
        name: 'main',
        isDefault: true,
        laneIndex: 0,
        headCommitId: 'c-2',
      ),
      BranchView(
        name: 'exp/more-pepper',
        isDefault: false,
        laneIndex: 1,
        headCommitId: 'c-3',
      ),
    ];

    setUp(() {
      mockCommitsRepo = MockCommitsRepository();

      when(
        () => mockCommitsRepo.getRecipeHistory(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          branch: any(named: 'branch'),
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CommitHistoryPage(
            commits: [c3, c2, c1],
            branches: branches,
            hasMore: false,
          ),
        ),
      );

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: 'hash-c1',
        ),
      ).thenAnswer((_) async => Ok(commitDetailC1));

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: 'hash-c2',
        ),
      ).thenAnswer((_) async => Ok(commitDetailC2));

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: 'c-1',
        ),
      ).thenAnswer((_) async => Ok(commitDetailC1));
    });

    Widget buildSubject({Size size = const Size(390, 844), String? branch}) {
      return ProviderScope(
        overrides: [
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => FakeAuthController(currentUserHandle: 'oscar'),
          ),
        ],
        child: MaterialApp(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: RecipeHistoryScreen(
                owner: 'oscar',
                slug: 'carbonara-clasica',
                branch: branch,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders Carbonara commits, tasting notes, and branch pills', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Crisp guanciale to 150g'), findsOneWidget);
      expect(find.text('More black pepper'), findsOneWidget);
      expect(find.text('Authentic Carbonara'), findsOneWidget);
      expect(find.textContaining('Better fat rendering'), findsOneWidget);
      expect(find.byType(TimelineCommitRow), findsNWidgets(3));
    });

    testWidgets('renders back button in AppBar', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('toggling Main line only filters timeline', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final mainLineChip = find.text('Main line only');
      expect(mainLineChip, findsOneWidget);

      await tester.tap(mainLineChip);
      await tester.pumpAndSettle();

      // Main line only retains c2 and c1
      expect(find.text('More black pepper'), findsNothing);
      expect(find.text('Crisp guanciale to 150g'), findsOneWidget);
      expect(find.text('Authentic Carbonara'), findsOneWidget);
    });

    testWidgets(
      'on expanded viewport renders TwoPaneLayout with commit details and CulinaryVisualDiffCard',
      (tester) async {
        await tester.pumpWidget(buildSubject(size: const Size(1280, 800)));
        await tester.pumpAndSettle();

        expect(find.byType(TwoPaneLayout), findsOneWidget);

        // Select c2 which has parent c1
        await tester.tap(find.text('Crisp guanciale to 150g'));
        await tester.pumpAndSettle();

        expect(find.byType(CulinaryVisualDiffCard), findsOneWidget);
        expect(find.textContaining('Start a Variant'), findsOneWidget);
      },
    );

    testWidgets(
      'displays bilingual branch filter pill when filtered by branch',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(RecipeHistoryScreen)),
        );
        await container
            .read(
              recipeHistoryControllerProvider(
                'oscar',
                'carbonara-clasica',
              ).notifier,
            )
            .filterByBranch('exp/more-pepper');
        await tester.pumpAndSettle();

        expect(find.text('Variant: More pepper'), findsOneWidget);
        expect(find.text('exp/more-pepper'), findsWidgets);
      },
    );

    testWidgets(
      'renders floating BackButton without an AppBar',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
      },
    );
  });
}

class FakeAuthController extends AuthController {
  FakeAuthController({this.currentUserHandle});

  final String? currentUserHandle;

  @override
  AuthState build() {
    if (currentUserHandle != null) {
      return AuthState.authenticated(
        user: AuthenticatedUser(
          id: 'user-1',
          handle: currentUserHandle!,
          email: '$currentUserHandle@example.com',
          createdAt: DateTime(2026, 1, 1),
        ),
      );
    }
    return const AuthState.guest();
  }
}
