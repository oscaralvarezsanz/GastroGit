import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/ingredient_row.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/domain/step_card.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/legal/presentation/public_account_deletion_info_screen.dart';
import 'package:gastrogit/features/legal/presentation/terms_of_service_screen.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_controller.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/data_export_provider.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/settings/presentation/data_export_sheet.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/profile/presentation/public_chef_profile_screen.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/commit_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/connected_step_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/phase4_test_fixtures.dart';
import '../helpers/pump_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _A11yProfileRepository implements ProfileRepository {
  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async => Ok(
    ChefProfile(
      id: 'usr-1',
      handle: 'mario',
      displayName: 'Chef Mario',
      createdAt: DateTime(2026, 1, 1),
    ),
  );

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(
    String handle,
  ) async => Ok(
    ChefProfile(
      id: 'usr-1',
      handle: handle,
      displayName: 'Chef $handle',
      createdAt: DateTime(2026, 1, 1),
    ),
  );

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async => const Ok(
    CursorPage<RecipeSummary>(items: [], nextCursor: null, hasMore: false),
  );

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async => const Ok(
    CursorPage<RecipeSummary>(items: [], nextCursor: null, hasMore: false),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _A11yRecipesRepository implements RecipesRepository {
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
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;
  late SharedPreferences testPrefs;
  final testUser = AuthenticatedUser(
    id: 'usr-1',
    handle: 'mario',
    displayName: 'Chef Mario',
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() async {
    mockAuthRepo = _MockAuthRepository();
    SharedPreferences.setMockInitialValues({});
    testPrefs = await SharedPreferences.getInstance();
  });

  group('Accessibility Guidelines Suite', () {
    final themes = [
      ('Light Theme', GastroTheme.light()),
      ('Dark Theme', GastroTheme.dark()),
    ];

    for (final (themeName, themeData) in themes) {
      group('Design System Components ($themeName)', () {
        testWidgets('GgButton meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            Center(
              child: GgButton(label: 'Commit Recipe', onPressed: () {}),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('GgIconButton meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            Center(
              child: GgIconButton(
                icon: const Icon(Icons.fork_right_rounded),
                semanticLabel: 'Fork recipe',
                onPressed: () {},
              ),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('GgTextField meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: GgTextField(label: 'Handle', hint: 'chef-handle'),
              ),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('IngredientRow meets tap target and label guidelines', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          const ingredient = IngredientView(
            slug: 'guanciale',
            name: 'Guanciale',
            quantity: QuantityView(amount: 150, unitCode: 'g'),
            preparation: 'cut into thick strips',
            anchor: true,
          );

          await tester.pumpGastro(
            IngredientRow(ingredient: ingredient, onTap: () {}),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('StepCard meets tap target and label guidelines', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          const step = StepView(
            id: 's1',
            number: 1,
            instruction: 'Beat the egg yolks with pecorino romano.',
            durationSeconds: 120,
            temperature: TemperatureView(
              degrees: 65,
              unit: TemperatureUnitView.c,
            ),
          );

          await tester.pumpGastro(
            StepCard(step: step, onTap: () {}),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('BranchPill meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          const branch = BranchView(
            name: 'main',
            isDefault: true,
            laneIndex: 0,
          );

          await tester.pumpGastro(
            Center(
              child: SizedBox(
                width: 180,
                height: 48,
                child: Center(
                  child: BranchPill(
                    branch: branch,
                    selected: true,
                    onTap: () {},
                  ),
                ),
              ),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('ConnectedStepCard meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Scaffold(
              body: ConnectedStepCard(
                step: step1,
                currentIngredients: [spaghettiIng, guancialeIng],
              ),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('CulinaryVisualDiffCard meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            Scaffold(body: CulinaryVisualDiffCard(diff: sampleCulinaryDiff)),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('ForceUpdateScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const ForceUpdateScreen(
              currentVersionOverride: '1.0.0',
              minVersionOverride: '2.0.0',
              latestVersionOverride: '2.1.0',
            ),
            theme: themeData,
            overrides: [
              clientPolicyControllerProvider.overrideWith(
                () => _FixedClientPolicyController(
                  const ClientCompatibilityState.compatible(),
                ),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('ReportRecipeSheet meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Scaffold(
              body: SingleChildScrollView(
                child: ReportRecipeSheet(
                  ownerHandle: 'oscar',
                  recipeSlug: 'carbonara-clasica',
                ),
              ),
            ),
            theme: themeData,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('BlockedChefsScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const BlockedChefsScreen(),
            theme: themeData,
            overrides: [
              blockedChefsControllerProvider.overrideWith(
                () => _FixedBlockedChefsController([
                  ChefProfile(
                    id: 'u2',
                    handle: 'spammer',
                    displayName: 'Spammer Chef',
                    createdAt: DateTime(2026, 1, 1),
                  ),
                ]),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('DataExportSheet meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Scaffold(body: DataExportSheet()),
            theme: themeData,
            overrides: [
              dataExportArchiveProvider.overrideWith(
                (ref) async => DataExportArchive(
                  exportedAt: DateTime.utc(2026, 11, 2),
                  recipeCount: 1,
                  commitCount: 2,
                  formattedJson: '{"handle":"mario"}',
                ),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('Legal screens meet guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          for (final screen in const [
            PrivacyPolicyScreen(),
            TermsOfServiceScreen(),
            PublicAccountDeletionInfoScreen(),
          ]) {
            await tester.pumpGastro(
              screen,
              theme: themeData,
              overrides: [
                authControllerProvider.overrideWith(
                  () => _FixedAuthController(const AuthState.guest()),
                ),
              ],
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          }
          handle.dispose();
        });
      });

      group('Screens ($themeName)', () {
        testWidgets('WelcomeScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(const WelcomeScreen(), theme: themeData);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('SignInScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const SignInScreen(),
            theme: themeData,
            overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('SignUpScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const SignUpScreen(),
            theme: themeData,
            overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('ExploreScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const ExploreScreen(),
            theme: themeData,
            overrides: [
              exploreRepositoryProvider.overrideWithValue(
                FakeExploreRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('MyRecipesScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const MyRecipesScreen(),
            theme: themeData,
            overrides: [
              authControllerProvider.overrideWith(
                () => FixedAuthController(
                  AuthState.authenticated(user: testChefOscar),
                ),
              ),
              recipesRepositoryProvider.overrideWithValue(
                FakeRecipesRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('RecipeDetailScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
            theme: themeData,
            overrides: [
              authControllerProvider.overrideWith(
                () => FixedAuthController(
                  AuthState.authenticated(user: testChefOscar),
                ),
              ),
              recipesRepositoryProvider.overrideWithValue(
                FakeRecipesRepository(),
              ),
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('CommitDetailScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const CommitDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              hash: 'a3f8a80123456789abcdef0123456789abcdef01',
            ),
            theme: themeData,
            overrides: [
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('RecipeEditorScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const RecipeEditorScreen(
              args: RecipeEditorArgs(
                owner: 'oscar',
                slug: 'carbonara-clasica',
                branch: 'main',
              ),
            ),
            theme: themeData,
            overrides: [
              recipesRepositoryProvider.overrideWithValue(
                FakeRecipesRepository(),
              ),
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('RecipeHistoryScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const RecipeHistoryScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
            theme: themeData,
            overrides: [
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('VariantSwitcherSheet meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Scaffold(
              body: SingleChildScrollView(
                child: VariantSwitcherSheet(
                  owner: 'oscar',
                  slug: 'carbonara-clasica',
                  activeBranch: branchMain,
                  isOwner: true,
                  currentCommitHash: 'a3f8a80123456789',
                ),
              ),
            ),
            theme: themeData,
            overrides: [
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('CreateVariantSheet meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const Scaffold(
              body: SingleChildScrollView(
                child: CreateVariantSheet(
                  owner: 'oscar',
                  slug: 'carbonara-clasica',
                  sourceCommitId: 'a3f8a80123456789',
                  sourceBranchName: 'main',
                ),
              ),
            ),
            theme: themeData,
            overrides: [
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('PublicChefProfileScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const PublicChefProfileScreen(handle: 'oscar'),
            theme: themeData,
            overrides: [
              profileRepositoryProvider.overrideWithValue(
                FakeProfileRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('ProfileScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const ProfileScreen(),
            theme: themeData,
            overrides: [
              authControllerProvider.overrideWith(
                () => _FixedAuthController(
                  AuthState.authenticated(user: testUser),
                ),
              ),
              profileRepositoryProvider.overrideWithValue(
                _A11yProfileRepository(),
              ),
              recipesRepositoryProvider.overrideWithValue(
                _A11yRecipesRepository(),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('SettingsScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const SettingsScreen(),
            theme: themeData,
            overrides: [
              sharedPreferencesProvider.overrideWithValue(testPrefs),
              authControllerProvider.overrideWith(
                () => _FixedAuthController(
                  AuthState.authenticated(user: testUser),
                ),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('DeleteAccountScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(
            const DeleteAccountScreen(),
            theme: themeData,
            overrides: [
              authControllerProvider.overrideWith(
                () => _FixedAuthController(
                  AuthState.authenticated(user: testUser),
                ),
              ),
            ],
          );

          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });

        testWidgets('NotFoundScreen meets guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpGastro(const NotFoundScreen(), theme: themeData);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });
      });
    }

    group('Specific Screen-Reader Semantics Checks', () {
      testWidgets(
        'CommitHash announces "commit a 3 f 8 a 8 0" with copy action hint',
        (tester) async {
          await tester.pumpGastro(
            const Scaffold(
              body: Center(
                child: CommitHash(
                  hash: 'a3f8a80123456789abcdef',
                  copyable: true,
                ),
              ),
            ),
          );

          final semantics = tester.getSemantics(find.byType(CommitHash));
          expect(semantics.label, equals('commit a 3 f 8 a 8 0'));
          expect(semantics.hint, equals('double tap to copy'));
          expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
        },
      );

      testWidgets(
        'IngredientRow announces spelled-out units and anchor/optional flags in en',
        (tester) async {
          const ingredient = IngredientView(
            slug: 'spaghetti',
            name: 'Spaghetti',
            quantity: QuantityView(amount: 320, unitCode: 'g'),
            preparation: 'al dente',
            anchor: true,
            optional: false,
          );

          await tester.pumpGastro(
            const Scaffold(body: IngredientRow(ingredient: ingredient)),
            locale: const Locale('en'),
          );

          final semantics = tester.getSemantics(find.byType(IngredientRow));
          expect(
            semantics.label,
            equals('320 grams, Spaghetti, al dente, Anchor ingredient'),
          );
        },
      );

      testWidgets('IngredientRow announces spelled-out units and flags in es', (
        tester,
      ) async {
        const ingredient = IngredientView(
          slug: 'spaghetti',
          name: 'Espaguetis',
          quantity: QuantityView(amount: 320, unitCode: 'g'),
          preparation: 'al dente',
          anchor: true,
          optional: false,
        );

        await tester.pumpGastro(
          const Scaffold(body: IngredientRow(ingredient: ingredient)),
          locale: const Locale('es'),
        );

        final semantics = tester.getSemantics(find.byType(IngredientRow));
        expect(
          semantics.label,
          equals('320 gramos, Espaguetis, al dente, Ingrediente ancla'),
        );
      });

      testWidgets(
        'StepCard announces "Step 1", instruction, duration, and temperature',
        (tester) async {
          const step = StepView(
            id: 's1',
            number: 1,
            instruction: 'Beat the egg yolks with pecorino.',
            durationSeconds: 120,
            temperature: TemperatureView(
              degrees: 65,
              unit: TemperatureUnitView.c,
            ),
          );

          await tester.pumpGastro(
            const Scaffold(body: StepCard(step: step)),
            locale: const Locale('en'),
          );

          final semantics = tester.getSemantics(find.byType(StepCard));
          expect(
            semantics.label,
            equals('Step 1, Beat the egg yolks with pecorino., 2 min, 65 °C'),
          );
        },
      );

      testWidgets(
        'GgIconButton and VisibilityBadge have non-empty semantics labels in en and es',
        (tester) async {
          for (final loc in [const Locale('en'), const Locale('es')]) {
            await tester.pumpGastro(
              Column(
                children: [
                  GgIconButton(
                    icon: const Icon(Icons.settings),
                    semanticLabel: loc.languageCode == 'es'
                        ? 'Ajustes'
                        : 'Settings',
                    onPressed: () {},
                  ),
                  const VisibilityBadge(isPublic: true),
                  const VisibilityBadge(isPublic: false),
                ],
              ),
              locale: loc,
            );

            final iconBtnSemantics = tester.getSemantics(
              find.byType(GgIconButton),
            );
            expect(iconBtnSemantics.label, isNotEmpty);

            final publicBadgeSemantics = tester.getSemantics(
              find.byType(VisibilityBadge).at(0),
            );
            expect(publicBadgeSemantics.label, isNotEmpty);
            expect(
              publicBadgeSemantics.label,
              equals(loc.languageCode == 'es' ? 'Público' : 'Public'),
            );

            final privateBadgeSemantics = tester.getSemantics(
              find.byType(VisibilityBadge).at(1),
            );
            expect(privateBadgeSemantics.label, isNotEmpty);
            expect(
              privateBadgeSemantics.label,
              equals(loc.languageCode == 'es' ? 'Privado' : 'Private'),
            );
          }
        },
      );
    });
  });
}

class _FixedAuthController extends AuthController {
  _FixedAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

class _FixedClientPolicyController extends ClientPolicyController {
  _FixedClientPolicyController(this._state);
  final ClientCompatibilityState _state;

  @override
  Future<ClientCompatibilityState> build() async => _state;
}

class _FixedBlockedChefsController extends BlockedChefsController {
  _FixedBlockedChefsController(this._chefs);
  final List<ChefProfile> _chefs;

  @override
  Future<List<ChefProfile>> build() async => _chefs;
}
