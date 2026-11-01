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
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_controller.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/recipes/presentation/history/widgets/timeline_commit_row.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/phase4_test_fixtures.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;
  late SharedPreferences prefs;
  late FakeExploreRepository fakeExploreRepo;
  late FakeRecipesRepository fakeRecipesRepo;
  late FakeBranchesRepository fakeBranchesRepo;
  late FakeCommitsRepository fakeCommitsRepo;
  late FakeProfileRepository fakeProfileRepo;

  setUp(() async {
    mockAuthRepo = _MockAuthRepository();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    fakeExploreRepo = FakeExploreRepository();
    fakeRecipesRepo = FakeRecipesRepository();
    fakeBranchesRepo = FakeBranchesRepository();
    fakeCommitsRepo = FakeCommitsRepository();
    fakeProfileRepo = FakeProfileRepository();

    when(
      () => mockAuthRepo.restoreSession(),
    ).thenAnswer((_) async => const AuthState.guest());
  });

  Widget buildApp({String? initialRoute, List<Override> extraOverrides = const []}) {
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
        exploreRepositoryProvider.overrideWithValue(fakeExploreRepo),
        recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
        branchesRepositoryProvider.overrideWithValue(fakeBranchesRepo),
        commitsRepositoryProvider.overrideWithValue(fakeCommitsRepo),
        profileRepositoryProvider.overrideWithValue(fakeProfileRepo),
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
            locale: preferences.localeOverride,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          );
        },
      ),
    );
  }

  group('Phase 4 MVP End-to-End User Journey (ADR-019)', () {
    testWidgets(
      'Full 6-stage culinary workflow: Explore -> View & Scale -> Variant -> Edit & Diff Commit -> Timeline -> Profile',
      (tester) async {
        // Use a wide tablet-like viewport to comfortably view all elements
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 1: Guest Explore & Search
        // ══════════════════════════════════════════════════════════════════════
        await tester.pumpWidget(buildApp(initialRoute: AppRoutes.explore));
        await tester.pumpAndSettle();

        expect(find.byType(ExploreScreen), findsOneWidget);
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Cacio e Pepe'), findsOneWidget);

        // Filter search for "carbonara"
        final searchField = find.byType(TextField);
        expect(searchField, findsOneWidget);
        await tester.enterText(searchField, 'carbonara');
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Cacio e Pepe'), findsNothing);

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 2: Recipe View, Connected Steps & Display Scaling
        // ══════════════════════════════════════════════════════════════════════
        await tester.tap(find.text('Carbonara Clásica'));
        await tester.pumpAndSettle();

        expect(find.byType(RecipeDetailScreen), findsOneWidget);
        expect(find.textContaining('Guanciale'), findsWidgets);
        expect(find.textContaining('150 g'), findsWidgets);
        expect(find.textContaining('8 min'), findsWidgets);

        // Tap 2× scaling chip
        final twoTimesChip = find.widgetWithText(GgChip, '2×');
        expect(twoTimesChip, findsOneWidget);
        await tester.tap(twoTimesChip);
        await tester.pumpAndSettle();

        // Verifies ingredients & inline step pill doubled to 300 g
        expect(find.textContaining('300'), findsWidgets);

        // Tap Baker's % chip
        final bakersChip = find.widgetWithText(GgChip, "Baker's %");
        expect(bakersChip, findsOneWidget);
        await tester.tap(bakersChip);
        await tester.pumpAndSettle();

        // Verifies anchor Spaghetti displays 100%
        expect(find.textContaining('100%'), findsWidgets);

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 3: Sign In & Variant Creation
        // ══════════════════════════════════════════════════════════════════════
        final container = ProviderScope.containerOf(
          tester.element(find.byType(RecipeDetailScreen)),
        );
        // Authenticate as @oscar
        container.read(authControllerProvider.notifier).state =
            AuthState.authenticated(user: testChefOscar);
        await tester.pumpAndSettle();

        // Tap BranchPill to open VariantSwitcherSheet
        final branchPill = find.byType(BranchPill).first;
        await tester.tap(branchPill);
        await tester.pumpAndSettle();

        expect(find.byType(VariantSwitcherSheet), findsOneWidget);

        // Tap "Start a new Variant"
        final startVariantButton = find.widgetWithText(GgButton, 'Start a new Variant');
        expect(startVariantButton, findsOneWidget);
        await tester.tap(startVariantButton);
        await tester.pumpAndSettle();

        expect(find.byType(CreateVariantSheet), findsOneWidget);

        // Select preset 🌶 Spicier
        final spicierPresetChip = find.widgetWithText(GgChip, '🌶 Spicier');
        expect(spicierPresetChip, findsOneWidget);
        await tester.tap(spicierPresetChip);
        await tester.pumpAndSettle();

        // Submit creation
        final createVariantButton = find.widgetWithText(GgButton, 'Create Variant');
        expect(createVariantButton, findsOneWidget);
        await tester.tap(createVariantButton);
        await tester.pumpAndSettle();

        // Now on the new variant branch /oscar/carbonara-clasica/tree/exp%2Fspicier
        expect(find.byType(RecipeDetailScreen), findsOneWidget);

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 4: Recipe Editor, Culinary Visual Diff & Tasting Note Commit
        // ══════════════════════════════════════════════════════════════════════
        final editDishButton = find.widgetWithText(GgButton, 'Edit Dish');
        expect(editDishButton, findsOneWidget);
        await tester.tap(editDishButton);
        await tester.pumpAndSettle();

        expect(find.byType(RecipeEditorScreen), findsOneWidget);

        final editorArgs = const RecipeEditorArgs(
          owner: 'oscar',
          slug: 'carbonara-clasica',
          branch: 'exp/spicier',
        );
        final editorController = container.read(
          recipeEditorControllerProvider(editorArgs).notifier,
        );

        // Update Guanciale quantity from 150g to 180g
        editorController.updateIngredient(
          1,
          guancialeIng.copyWith(
            quantity: const QuantityView(amount: 180, unitCode: 'g'),
          ),
        );
        // Update Step 1 temperature to 150°C
        editorController.updateStep(
          0,
          step1.copyWith(
            temperature: const TemperatureView(
              degrees: 150,
              unit: TemperatureUnitView.c,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verifies the live CulinaryVisualDiffCard is shown
        expect(find.byType(CulinaryVisualDiffCard), findsOneWidget);
        expect(find.textContaining('Guanciale'), findsWidgets);
        expect(find.textContaining('180'), findsWidgets);
        expect(find.textContaining('150°C'), findsWidgets);

        // Fill in What changed? and Tasting Note
        editorController.setWhatChanged(
          'Increase guanciale to 180g and lower rendering heat',
        );
        editorController.setTastingNote(
          'Slower render keeps guanciale tender inside',
        );
        await tester.pumpAndSettle();

        // Tap Record Iteration
        final recordIterationButton = find.widgetWithText(
          GgButton,
          'Record Iteration',
        );
        expect(recordIterationButton, findsOneWidget);
        await tester.tap(recordIterationButton);
        await tester.pumpAndSettle();

        // Pop back to RecipeDetailScreen
        expect(find.byType(RecipeDetailScreen), findsOneWidget);

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 5: Multi-Lane History Graph & Commit Inspection
        // ══════════════════════════════════════════════════════════════════════
        final historyButton = find.widgetWithText(GgButton, 'History');
        expect(historyButton, findsOneWidget);
        await tester.tap(historyButton);
        await tester.pumpAndSettle();

        expect(find.byType(RecipeHistoryScreen), findsOneWidget);
        expect(find.byType(TimelineCommitRow), findsOneWidget);
        expect(find.textContaining('Traditional preparation without cream'), findsWidgets);

        // Tap commit row to inspect commit detail in TwoPaneLayout or direct route
        await tester.tap(find.byType(TimelineCommitRow).first);
        await tester.pumpAndSettle();

        // On expanded viewport, TwoPaneLayout right pane displays TastingNoteCallout
        expect(find.byType(TastingNoteCallout), findsWidgets);

        // Also test direct deep link to CommitDetailScreen
        container.read(appRouterProvider).go(
          AppRoutes.commit('oscar', 'carbonara-clasica', 'a3f8a80123456789abcdef0123456789abcdef01'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CommitDetailScreen), findsOneWidget);
        expect(find.byType(TastingNoteCallout), findsOneWidget);

        // ══════════════════════════════════════════════════════════════════════
        // STAGE 6: Profile & User Recipes
        // ══════════════════════════════════════════════════════════════════════
        container.read(appRouterProvider).go(AppRoutes.profile);
        await tester.pumpAndSettle();

        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.textContaining('Chef Oscar'), findsWidgets);
        expect(find.textContaining('Carbonara Clásica'), findsWidgets);
      },
    );
  });
}
