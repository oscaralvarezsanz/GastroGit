import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/connected_step_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class MockCommitsRepository extends Mock implements CommitsRepository {}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

void main() {
  group('CommitDetailScreen', () {
    late MockCommitsRepository mockCommitsRepo;

    const rootSnapshot = RecipeSnapshotView(
      ingredients: [
        IngredientView(
          slug: 'spaghetti',
          name: 'Spaghetti',
          quantity: QuantityView(amount: 320, unitCode: 'g'),
          anchor: true,
        ),
        IngredientView(
          slug: 'bacon',
          name: 'Bacon',
          quantity: QuantityView(amount: 100, unitCode: 'g'),
        ),
      ],
      steps: [
        StepView(id: 's1', number: 1, instruction: 'Fry @bacon until crisp'),
      ],
      metadata: CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: 'easy',
      ),
    );

    final rootCommitDetail = CommitDetail(
      id: 'c1',
      recipeId: 'rec-1',
      authorId: 'u1',
      hash: 'root1234567',
      rawMessage:
          'feat: initial carbonara draft\n\nFirst draft with standard supermarket bacon.',
      headline: 'feat: initial carbonara draft',
      tastingNote: 'First draft with standard supermarket bacon.',
      snapshot: rootSnapshot,
      createdAt: DateTime.utc(2026, 10, 20),
    );

    const childSnapshot = RecipeSnapshotView(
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

    final childCommitDetail = CommitDetail(
      id: 'c2',
      recipeId: 'rec-1',
      authorId: 'u1',
      parentId: 'root1234567',
      hash: 'child4567890',
      rawMessage:
          'refactor: switch bacon to cured guanciale\n\nGuanciale renders richer fat; pecorino crust is superior.',
      headline: 'refactor: switch bacon to cured guanciale',
      tastingNote: 'Guanciale renders richer fat; pecorino crust is superior.',
      snapshot: childSnapshot,
      createdAt: DateTime.utc(2026, 10, 25),
    );

    setUp(() {
      mockCommitsRepo = MockCommitsRepository();
    });

    testWidgets(
      'renders root commit: no diff card, initial creation callout, snapshot preview',
      (tester) async {
        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            commitHash: 'root1234567',
          ),
        ).thenAnswer((_) async => Ok(rootCommitDetail));

        await tester.pumpGastro(
          const CommitDetailScreen(
            owner: 'oscar',
            slug: 'carbonara',
            hash: 'root1234567',
          ),
          size: const Size(1200, 900),
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );

        // Check header info
        expect(find.text('oscar/carbonara'), findsWidgets);
        expect(find.text('feat: initial carbonara draft'), findsOneWidget);
        expect(find.text('@oscar'), findsOneWidget);
        expect(find.text('#root123'), findsOneWidget);

        // Tasting notes
        expect(find.byType(TastingNoteCallout), findsOneWidget);
        expect(
          find.text('First draft with standard supermarket bacon.'),
          findsOneWidget,
        );

        // Diff card should NOT be present for root commit
        expect(find.byType(CulinaryVisualDiffCard), findsNothing);
        expect(find.textContaining('Initial recipe creation'), findsOneWidget);

        // Snapshot preview
        expect(find.text('Spaghetti'), findsOneWidget);
        expect(find.text('Bacon'), findsOneWidget);
        expect(find.byType(ConnectedStepCard), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText().contains('Fry'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders child commit with CulinaryVisualDiffCard and snapshot',
      (tester) async {
        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            commitHash: 'child4567890',
          ),
        ).thenAnswer((_) async => Ok(childCommitDetail));

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            commitHash: 'root1234567',
          ),
        ).thenAnswer((_) async => Ok(rootCommitDetail));

        await tester.pumpGastro(
          const CommitDetailScreen(
            owner: 'oscar',
            slug: 'carbonara',
            hash: 'child4567890',
          ),
          size: const Size(1200, 900),
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );

        // Diff card should be present
        expect(find.byType(CulinaryVisualDiffCard), findsOneWidget);
        expect(
          find.text('Guanciale'),
          findsWidgets,
        ); // in diff card and snapshot
        expect(
          find.textContaining('Bacon'),
          findsOneWidget,
        ); // in diff card swap: Bacon -> Guanciale

        // Tasting note
        expect(find.byType(TastingNoteCallout), findsOneWidget);
        expect(
          find.text(
            'Guanciale renders richer fat; pecorino crust is superior.',
          ),
          findsOneWidget,
        );

        // Interactive scaling & Baker's % in historical snapshot
        expect(find.text('150\u00A0g'), findsOneWidget);
        await tester.tap(find.text('2×'));
        await tester.pumpAndSettle();
        expect(find.text('300\u00A0g'), findsOneWidget);

        await tester.tap(find.text("Baker's %"));
        await tester.pumpAndSettle();
        expect(find.text('100%'), findsOneWidget); // Spaghetti 320g anchor
      },
    );

    testWidgets('renders back button in AppBar', (tester) async {
      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          commitHash: 'root1234567',
        ),
      ).thenAnswer((_) async => Ok(rootCommitDetail));

      await tester.pumpGastro(
        const CommitDetailScreen(
          owner: 'oscar',
          slug: 'carbonara',
          hash: 'root1234567',
        ),
        overrides: [
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('tapping Start a Variant as owner opens CreateVariantSheet', (
      tester,
    ) async {
      when(
        () => mockCommitsRepo.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          commitHash: 'root1234567',
        ),
      ).thenAnswer((_) async => Ok(rootCommitDetail));

      final ownerUser = AuthenticatedUser(
        id: 'u1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.local',
        createdAt: DateTime.utc(2026, 1, 1),
      );

      await tester.pumpGastro(
        const CommitDetailScreen(
          owner: 'oscar',
          slug: 'carbonara',
          hash: 'root1234567',
        ),
        overrides: [
          commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          authControllerProvider.overrideWith(
            () => _TestAuthController(AuthState.authenticated(user: ownerUser)),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final startVariantBtn = find.widgetWithText(GgButton, 'Start a Variant');
      expect(startVariantBtn, findsOneWidget);
      await tester.tap(startVariantBtn);
      await tester.pumpAndSettle();

      expect(find.text('Start a new Variant'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CreateVariantSheet && w.sourceCommitId == 'c1',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'renders floating BackButton without AppBar and places headline above RecipeAddress',
      (tester) async {
        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            commitHash: 'root1234567',
          ),
        ).thenAnswer((_) async => Ok(rootCommitDetail));

        await tester.pumpGastro(
          const CommitDetailScreen(
            owner: 'oscar',
            slug: 'carbonara',
            hash: 'root1234567',
          ),
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const AuthState.guest()),
            ),
          ],
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);

        final headlineDy = tester
            .getTopLeft(find.text('feat: initial carbonara draft'))
            .dy;
        final addressDy = tester.getTopLeft(find.byType(RecipeAddress)).dy;
        expect(headlineDy, lessThan(addressDy));
      },
    );

    testWidgets(
      'renders tappable hero cover photo with caption from commit snapshot',
      (tester) async {
        const cover = MediaRefView(
          mediaId: 'commit-cover-1',
          altText: 'Carbonara commit snapshot photo',
        );
        final commitWithCover = rootCommitDetail.copyWith(
          snapshot: rootSnapshot.copyWith(coverPhoto: cover),
        );

        when(
          () => mockCommitsRepo.getCommit(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            commitHash: 'root1234567',
          ),
        ).thenAnswer((_) async => Ok(commitWithCover));

        await tester.pumpGastro(
          const CommitDetailScreen(
            owner: 'oscar',
            slug: 'carbonara',
            hash: 'root1234567',
          ),
          size: const Size(1200, 900),
          overrides: [
            commitsRepositoryProvider.overrideWithValue(mockCommitsRepo),
          ],
        );
        await tester.pumpAndSettle();

        final imageFinder = find.byType(GastroNetworkImage);
        expect(imageFinder, findsOneWidget);
        expect(tester.widget<GastroNetworkImage>(imageFinder).media, cover);
        expect(find.text('Carbonara commit snapshot photo'), findsOneWidget);

        await tester.tap(imageFinder);
        await tester.pumpAndSettle();

        expect(find.byType(PhotoLightbox), findsOneWidget);
      },
    );
  });
}
