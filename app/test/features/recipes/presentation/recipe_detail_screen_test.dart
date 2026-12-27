import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class MockRecipesRepository extends Mock implements RecipesRepository {}

class MockBranchesRepository extends Mock implements BranchesRepository {}

class MockCommitsRepository extends Mock implements CommitsRepository {}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

void main() {
  group('RecipeDetailScreen', () {
    late MockRecipesRepository mockRecipesRepo;
    late MockBranchesRepository mockBranchesRepo;
    late MockCommitsRepository mockCommitsRepo;

    final sampleSummary = RecipeSummary(
      id: 'rec-1',
      ownerId: 'u1',
      ownerHandle: 'oscar',
      name: 'Carbonara Clásica',
      slug: 'carbonara-clasica',
      description:
          'Auténtica carbonara romana con guanciale y pecorino romano.',
      isPublic: true,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    final headCommitView = CommitView(
      hash: 'a1b2c3d',
      message: 'feat: add guanciale',
      authorHandle: 'oscar',
      createdAt: DateTime.utc(2026, 10, 20),
    );

    final recipeDetail = RecipeDetail(
      summary: sampleSummary,
      defaultBranchName: 'main',
      headCommit: headCommitView,
    );

    const mainBranch = BranchView(name: 'main', isDefault: true);

    const snapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'spaghetti',
          name: 'Spaghetti',
          quantity: QuantityView(amount: 320, unitCode: 'g'),
          anchor: true,
        ),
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
          instruction: 'Crisp @guanciale in skillet for [8 min]',
          durationSeconds: 480,
        ),
      ],
      metadata: CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: 'medium',
      ),
    );

    final commitDetail = CommitDetail(
      id: 'c1',
      recipeId: 'rec-1',
      authorId: 'u1',
      hash: 'a1b2c3d',
      rawMessage: 'feat: add guanciale',
      headline: 'Add guanciale',
      tastingNote: 'Crisped to golden perfection.',
      snapshot: snapshot,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    final ownerUser = AuthenticatedUser(
      id: 'u1',
      handle: 'oscar',
      displayName: 'Oscar',
      email: 'oscar@gastrogit.local',
      createdAt: DateTime.utc(2026, 10, 20),
    );

    setUp(() {
      mockRecipesRepo = MockRecipesRepository();
      mockBranchesRepo = MockBranchesRepository();
      mockCommitsRepo = MockCommitsRepository();

      when(
        () => mockRecipesRepo.getRecipe(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer((_) async => Ok(recipeDetail));

      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer((_) async => const Ok([mainBranch]));

      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          commitHash: 'a1b2c3d',
        ),
      ).thenAnswer((_) async => Ok(commitDetail));
    });

    testWidgets(
      'renders Carbonara header, metadata, ingredients, tasting note, and owner actions',
      (tester) async {
        await tester.pumpGastro(
          const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: ownerUser)),
            ),
          ],
        );
        await tester.pumpAndSettle();

        // No AppBar; title sits above RecipeAddress in the body header
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.byType(RecipeAddress), findsOneWidget);
        expect(find.text('/carbonara-clasica'), findsOneWidget);
        final titleDy = tester.getTopLeft(find.text('Carbonara Clásica')).dy;
        final addressDy = tester.getTopLeft(find.byType(RecipeAddress)).dy;
        expect(titleDy, lessThan(addressDy));

        // Branch pill (bilingual selector, no duplicate standalone 'Original' chip)
        expect(find.text('Variant: Original'), findsOneWidget);
        expect(find.text('main'), findsOneWidget);
        expect(find.text('Original'), findsNothing);

        // Tasting note callout
        expect(find.text('Crisped to golden perfection.'), findsOneWidget);

        // Ingredients
        expect(find.text('Spaghetti'), findsOneWidget);
        expect(find.text('Guanciale'), findsOneWidget);

        // Connected step
        expect(find.text('1'), findsOneWidget);

        // Owner sees Edit Dish and Start a Variant buttons
        expect(find.text('Edit Dish'), findsOneWidget);
        expect(find.text('Start a Variant'), findsOneWidget);
      },
    );

    testWidgets(
      'scaling 2x doubles amounts and bakers % toggle shows percentages',
      (tester) async {
        await tester.pumpGastro(
          const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: ownerUser)),
            ),
          ],
        );
        await tester.pumpAndSettle();

        // Tap 2x
        await tester.tap(find.text('2×'));
        await tester.pumpAndSettle();

        // Multiplier updated
        expect(find.text('Scaled preview (2×)'), findsOneWidget);
        expect(find.text('640\u00A0g'), findsOneWidget);

        // Reset to 1x
        await tester.tap(find.text('Reset to 1×'));
        await tester.pumpAndSettle();
        expect(find.text('320\u00A0g'), findsOneWidget);

        // Tap Baker's %
        await tester.tap(find.text("Baker's %"));
        await tester.pumpAndSettle();

        expect(find.text('100%'), findsOneWidget);
        expect(find.text('46.88%'), findsOneWidget);
      },
    );

    testWidgets('guest or non-owner does not see Edit Dish or owner actions', (
      tester,
    ) async {
      await tester.pumpGastro(
        const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
        overrides: [
          recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => _TestAuthController(const AuthState.guest()),
          ),
        ],
      );
      await tester.pumpAndSettle();

      // Guest should NOT see Edit Dish or Start a Variant
      expect(find.text('Edit Dish'), findsNothing);
      expect(find.text('Start a Variant'), findsNothing);
    });

    testWidgets('renders back button in AppBar', (tester) async {
      await tester.pumpGastro(
        const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
        overrides: [
          recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => _TestAuthController(const AuthState.guest()),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('tapping BranchPill opens variant switcher sheet', (
      tester,
    ) async {
      await tester.pumpGastro(
        const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
        overrides: [
          recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => _TestAuthController(AuthState.authenticated(user: ownerUser)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      // Tap BranchPill
      final branchPill = find.byWidgetPredicate(
        (w) => w is BranchPill && w.branch.name == 'main',
      );
      expect(branchPill, findsOneWidget);
      await tester.tap(branchPill);
      await tester.pumpAndSettle();

      expect(find.text('Recipe Variants'), findsOneWidget);
    });

    testWidgets('tapping Start a Variant button opens create variant sheet', (
      tester,
    ) async {
      await tester.pumpGastro(
        const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
        overrides: [
          recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => _TestAuthController(AuthState.authenticated(user: ownerUser)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start a Variant'));
      await tester.pumpAndSettle();

      expect(find.text('Start a new Variant'), findsOneWidget);
    });

    testWidgets('tapping ChefChip navigates to chef public profile', (
      tester,
    ) async {
      String? pushedLocation;
      final testRouter = GoRouter(
        initialLocation: '/oscar/carbonara-clasica',
        routes: [
          GoRoute(
            path: '/oscar/carbonara-clasica',
            builder: (context, state) => const RecipeDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
          ),
          GoRoute(
            path: AppRoutes.userProfilePattern,
            builder: (context, state) {
              pushedLocation = state.uri.toString();
              return const Scaffold(body: Text('Chef Profile Screen'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: ownerUser)),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: testRouter,
            theme: GastroTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chefChip = find.byType(ChefChip);
      expect(chefChip, findsOneWidget);

      await tester.tap(chefChip);
      await tester.pumpAndSettle();

      expect(pushedLocation, equals('/users/oscar'));
      expect(find.text('Chef Profile Screen'), findsOneWidget);
    });

    testWidgets(
      'renders tappable hero cover photo with caption, step photo, and owner avatar',
      (tester) async {
        const cover = MediaRefView(
          mediaId: 'cover-1',
          altText: 'Freshly plated Roman carbonara',
        );
        const ownerAvatar = MediaRefView(
          mediaId: 'avatar-1',
          url: 'https://cdn.example.com/oscar.webp',
        );
        const stepPhoto = MediaRefView(
          mediaId: 'step-1-photo',
          altText: 'Guanciale sizzling',
        );

        when(
          () => mockRecipesRepo.getRecipe(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer(
          (_) async => Ok(
            recipeDetail.copyWith(
              summary: sampleSummary.copyWith(
                ownerAvatar: ownerAvatar,
                coverPhoto: cover,
              ),
            ),
          ),
        );

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'a1b2c3d',
          ),
        ).thenAnswer(
          (_) async => Ok(
            commitDetail.copyWith(
              snapshot: snapshot.copyWith(
                steps: [snapshot.steps.first.copyWith(photo: stepPhoto)],
              ),
            ),
          ),
        );

        await tester.pumpGastro(
          const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () =>
                  _TestAuthController(AuthState.authenticated(user: ownerUser)),
            ),
          ],
        );
        await tester.pumpAndSettle();

        final chefChip = tester.widget<ChefChip>(find.byType(ChefChip));
        expect(chefChip.avatar, ownerAvatar);

        expect(find.byType(GastroNetworkImage), findsNWidgets(2));
        expect(find.text('Freshly plated Roman carbonara'), findsOneWidget);
        expect(find.text('Guanciale sizzling'), findsOneWidget);

        await tester.tap(find.byType(GastroNetworkImage).first);
        await tester.pumpAndSettle();

        expect(find.byType(PhotoLightbox), findsOneWidget);
      },
    );

    testWidgets(
      'falls back to commit snapshot coverPhoto when recipe summary coverPhoto is null',
      (tester) async {
        const snapshotCover = MediaRefView(
          mediaId: 'snap-cover',
          altText: 'Snapshot cover dish',
        );

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'a1b2c3d',
          ),
        ).thenAnswer(
          (_) async => Ok(
            commitDetail.copyWith(
              snapshot: snapshot.copyWith(coverPhoto: snapshotCover),
            ),
          ),
        );

        await tester.pumpGastro(
          const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const AuthState.guest()),
            ),
          ],
        );
        await tester.pumpAndSettle();

        expect(find.byType(GastroNetworkImage), findsOneWidget);
        expect(find.text('Snapshot cover dish'), findsOneWidget);
      },
    );

    testWidgets(
      'non-default branch uses branch snapshot coverPhoto instead of summary coverPhoto',
      (tester) async {
        const defaultCover = MediaRefView(
          mediaId: 'default-cover',
          altText: 'Default main branch dish',
        );
        const variantCover = MediaRefView(
          mediaId: 'variant-cover',
          altText: 'Spicier variant dish',
        );
        const variantBranch = BranchView(
          name: 'exp/spicier',
          isDefault: false,
          headCommitId: 'b2c3d4e',
        );

        when(
          () => mockRecipesRepo.getRecipe(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer(
          (_) async => Ok(
            recipeDetail.copyWith(
              summary: sampleSummary.copyWith(coverPhoto: defaultCover),
            ),
          ),
        );

        when(
          () => mockBranchesRepo.listBranches(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer((_) async => const Ok([mainBranch, variantBranch]));

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'b2c3d4e',
          ),
        ).thenAnswer(
          (_) async => Ok(
            commitDetail.copyWith(
              hash: 'b2c3d4e',
              snapshot: snapshot.copyWith(coverPhoto: variantCover),
            ),
          ),
        );

        await tester.pumpGastro(
          const RecipeDetailScreen(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            branch: 'exp/spicier',
          ),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const AuthState.guest()),
            ),
          ],
        );
        await tester.pumpAndSettle();

        final heroImage = tester.widget<GastroNetworkImage>(
          find.byType(GastroNetworkImage),
        );
        expect(heroImage.media.mediaId, 'variant-cover');
        expect(find.text('Spicier variant dish'), findsOneWidget);
        expect(find.text('Default main branch dish'), findsNothing);
      },
    );

    testWidgets(
      'non-default branch with null snapshot coverPhoto shows no hero cover even when summary has coverPhoto',
      (tester) async {
        const defaultCover = MediaRefView(
          mediaId: 'default-cover',
          altText: 'Default main branch dish',
        );
        const variantBranch = BranchView(
          name: 'exp/spicier',
          isDefault: false,
          headCommitId: 'b2c3d4e',
        );

        when(
          () => mockRecipesRepo.getRecipe(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer(
          (_) async => Ok(
            recipeDetail.copyWith(
              summary: sampleSummary.copyWith(coverPhoto: defaultCover),
            ),
          ),
        );

        when(
          () => mockBranchesRepo.listBranches(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer((_) async => const Ok([mainBranch, variantBranch]));

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
            commitHash: 'b2c3d4e',
          ),
        ).thenAnswer(
          (_) async => Ok(
            commitDetail.copyWith(
              hash: 'b2c3d4e',
              snapshot: snapshot.copyWith(coverPhoto: null),
            ),
          ),
        );

        await tester.pumpGastro(
          const RecipeDetailScreen(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            branch: 'exp/spicier',
          ),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(mockRecipesRepo),
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const AuthState.guest()),
            ),
          ],
        );
        await tester.pumpAndSettle();

        expect(find.byType(GastroNetworkImage), findsNothing);
        expect(find.text('Default main branch dish'), findsNothing);
      },
    );
  });
}
