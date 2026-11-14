import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/domain/commit_node.dart';
import 'package:gastrogit/design_system/domain/ingredient_row.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/domain/step_card.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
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

class _TextScaleProfileRepository implements ProfileRepository {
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

class _TextScaleRecipesRepository implements RecipesRepository {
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

  const compactSize = Size(375, 667);
  const textScale200 = 2.0;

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

  group('200% Dynamic Type Scaling (375x667, zero RenderFlex overflow)', () {
    group('Composite Domain Widgets', () {
      testWidgets(
        'Carbonara ingredients list renders at 2.0x without overflow',
        (tester) async {
          const ingredients = [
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
              preparation: 'sliced into thick strips and crisped slowly',
            ),
            IngredientView(
              slug: 'pecorino',
              name: 'Pecorino Romano DOP',
              quantity: QuantityView(amount: 50, unitCode: 'g'),
              preparation: 'finely grated',
            ),
            IngredientView(
              slug: 'egg-yolk',
              name: 'Egg yolks',
              quantity: QuantityView(amount: 4, unitCode: 'unit'),
            ),
            IngredientView(
              slug: 'black-pepper',
              name: 'Freshly ground black pepper',
              quantity: QuantityView(amount: null, unitCode: 'to_taste'),
            ),
            IngredientView(
              slug: 'grana-padano',
              name: 'Grana Padano',
              quantity: QuantityView(amount: 20, unitCode: 'g'),
              optional: true,
            ),
          ];

          await tester.pumpGastro(
            Scaffold(
              body: ListView(
                children: [
                  for (final ing in ingredients) IngredientRow(ingredient: ing),
                ],
              ),
            ),
            size: compactSize,
            textScale: textScale200,
          );

          expect(tester.takeException(), isNull);
          expect(
            find.byType(IngredientRow, skipOffstage: false),
            findsNWidgets(ingredients.length),
          );
        },
      );

      testWidgets('Carbonara steps list renders at 2.0x without overflow', (
        tester,
      ) async {
        const steps = [
          StepView(
            id: 's1',
            number: 1,
            instruction:
                'In a warm mixing bowl, vigorously whisk egg yolks and grated Pecorino Romano into a creamy paste.',
            durationSeconds: 120,
            temperature: TemperatureView(
              degrees: 65,
              unit: TemperatureUnitView.c,
            ),
          ),
          StepView(
            id: 's2',
            number: 2,
            instruction:
                'Cook guanciale in a dry skillet over medium-low heat until crisp and translucent.',
            durationSeconds: 480,
            temperature: TemperatureView(
              degrees: 140,
              unit: TemperatureUnitView.c,
            ),
          ),
          StepView(
            id: 's3',
            number: 3,
            instruction:
                'Toss hot spaghetti into pan off the heat, add egg cream, and emulsify with pasta water.',
          ),
        ];

        await tester.pumpGastro(
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final step in steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StepCard(step: step),
                  ),
              ],
            ),
          ),
          size: compactSize,
          textScale: textScale200,
        );

        expect(tester.takeException(), isNull);
        expect(
          find.byType(StepCard, skipOffstage: false),
          findsNWidgets(steps.length),
        );
      });

      testWidgets(
        'CommitNode with multiple branch pills renders at 2.0x without overflow',
        (tester) async {
          final commit = CommitView(
            hash:
                'a3f8a80123456789abcdef0123456789abcdef0123456789abcdef0123456789',
            message:
                'feat: add guanciale crisping step with temperature control and pasta water emulsion',
            authorHandle: 'mario',
            authorName: 'Chef Mario',
            createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
            isMerge: false,
          );

          const branches = [
            BranchView(name: 'main', isDefault: true, laneIndex: 0),
            BranchView(name: 'exp/more-pepper', isDefault: false, laneIndex: 1),
            BranchView(
              name: 'exp/grana-padano-40',
              isDefault: false,
              laneIndex: 2,
            ),
          ];

          await tester.pumpGastro(
            Scaffold(
              body: ListView(
                children: [
                  CommitNode(
                    commit: commit,
                    laneColor: const Color(0xFFB8321C),
                    isHead: true,
                    branches: branches,
                  ),
                ],
              ),
            ),
            size: compactSize,
            textScale: textScale200,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(CommitNode), findsOneWidget);
        },
      );

      testWidgets('showGgDialog action buttons wrap at 2.0x without overflow', (
        tester,
      ) async {
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showGgDialog<void>(
                    context: context,
                    title: 'Discard Changes?',
                    content: const Text(
                      'All modifications to your recipe branch will be permanently lost.',
                    ),
                    secondaryAction: GgButton(
                      label: 'Keep Editing',
                      variant: GgButtonVariant.ghost,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    primaryAction: GgButton(
                      label: 'Discard Permanently',
                      variant: GgButtonVariant.primary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  );
                },
                child: const Text('Open Dialog'),
              );
            },
          ),
          size: compactSize,
          textScale: textScale200,
        );

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Discard Permanently'), findsOneWidget);
        expect(find.text('Keep Editing'), findsOneWidget);
      });

      testWidgets('ConnectedStepCard at 2.0x in en and es', (tester) async {
        for (final loc in [const Locale('en'), const Locale('es')]) {
          await tester.pumpGastro(
            Scaffold(
              body: ListView(
                children: const [
                  ConnectedStepCard(
                    step: step1,
                    currentIngredients: [spaghettiIng, guancialeIng],
                  ),
                ],
              ),
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
          );
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('CulinaryVisualDiffCard at 2.0x in en and es', (
        tester,
      ) async {
        for (final loc in [const Locale('en'), const Locale('es')]) {
          await tester.pumpGastro(
            Scaffold(
              body: ListView(
                children: [CulinaryVisualDiffCard(diff: sampleCulinaryDiff)],
              ),
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
          );
          expect(tester.takeException(), isNull);
        }
      });
    });

    group('Phase 3 & 4 Screens at 200% Text Scaling', () {
      testWidgets('WelcomeScreen', (tester) async {
        await tester.pumpGastro(
          const WelcomeScreen(),
          size: compactSize,
          textScale: textScale200,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('SignInScreen', (tester) async {
        await tester.pumpGastro(
          const SignInScreen(),
          size: compactSize,
          textScale: textScale200,
          overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('SignUpScreen', (tester) async {
        await tester.pumpGastro(
          const SignUpScreen(),
          size: compactSize,
          textScale: textScale200,
          overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
        );
        expect(tester.takeException(), isNull);
      });

      for (final loc in [const Locale('en'), const Locale('es')]) {
        final lang = loc.languageCode;

        testWidgets('ExploreScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const ExploreScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              exploreRepositoryProvider.overrideWithValue(
                FakeExploreRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('MyRecipesScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const MyRecipesScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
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
          expect(tester.takeException(), isNull);
        });

        testWidgets('RecipeDetailScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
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
          expect(tester.takeException(), isNull);
        });

        testWidgets('CommitDetailScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const CommitDetailScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              hash: 'a3f8a80123456789abcdef0123456789abcdef01',
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('RecipeEditorScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const RecipeEditorScreen(
              args: RecipeEditorArgs(
                owner: 'oscar',
                slug: 'carbonara-clasica',
                branch: 'main',
              ),
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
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
          expect(tester.takeException(), isNull);
        });

        testWidgets('RecipeHistoryScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const RecipeHistoryScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('VariantSwitcherSheet ($lang)', (tester) async {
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
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('CreateVariantSheet ($lang)', (tester) async {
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
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('PublicChefProfileScreen ($lang)', (tester) async {
          await tester.pumpGastro(
            const PublicChefProfileScreen(handle: 'oscar'),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              profileRepositoryProvider.overrideWithValue(
                FakeProfileRepository(),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('ProfileScreen', (tester) async {
        await tester.pumpGastro(
          const ProfileScreen(),
          size: compactSize,
          textScale: textScale200,
          overrides: [
            authControllerProvider.overrideWith(
              () =>
                  _FixedAuthController(AuthState.authenticated(user: testUser)),
            ),
            profileRepositoryProvider.overrideWithValue(
              _TextScaleProfileRepository(),
            ),
            recipesRepositoryProvider.overrideWithValue(
              _TextScaleRecipesRepository(),
            ),
          ],
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('SettingsScreen', (tester) async {
        await tester.pumpGastro(
          const SettingsScreen(),
          size: compactSize,
          textScale: textScale200,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(testPrefs),
            authControllerProvider.overrideWith(
              () =>
                  _FixedAuthController(AuthState.authenticated(user: testUser)),
            ),
          ],
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('DeleteAccountScreen', (tester) async {
        await tester.pumpGastro(
          const DeleteAccountScreen(),
          size: compactSize,
          textScale: textScale200,
          overrides: [
            authControllerProvider.overrideWith(
              () =>
                  _FixedAuthController(AuthState.authenticated(user: testUser)),
            ),
          ],
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('NotFoundScreen', (tester) async {
        await tester.pumpGastro(
          const NotFoundScreen(),
          size: compactSize,
          textScale: textScale200,
        );
        expect(tester.takeException(), isNull);
      });

      for (final loc in [const Locale('en'), const Locale('es')]) {
        testWidgets('ForceUpdateScreen (${loc.languageCode})', (tester) async {
          await tester.pumpGastro(
            const ForceUpdateScreen(
              currentVersionOverride: '1.0.0',
              minVersionOverride: '2.0.0',
              latestVersionOverride: '2.1.0',
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              clientPolicyControllerProvider.overrideWith(
                () => _FixedClientPolicyController(
                  const ClientCompatibilityState.compatible(),
                ),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('ReportRecipeSheet (${loc.languageCode})', (tester) async {
          await tester.pumpGastro(
            const Scaffold(
              body: SingleChildScrollView(
                child: ReportRecipeSheet(
                  ownerHandle: 'oscar',
                  recipeSlug: 'carbonara-clasica',
                ),
              ),
            ),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('BlockedChefsScreen (${loc.languageCode})', (tester) async {
          await tester.pumpGastro(
            const BlockedChefsScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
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
          expect(tester.takeException(), isNull);
        });

        testWidgets('DataExportSheet (${loc.languageCode})', (tester) async {
          await tester.pumpGastro(
            const Scaffold(body: DataExportSheet()),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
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
          expect(tester.takeException(), isNull);
        });

        testWidgets('PrivacyPolicyScreen (${loc.languageCode})', (
          tester,
        ) async {
          await tester.pumpGastro(
            const PrivacyPolicyScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('TermsOfServiceScreen (${loc.languageCode})', (
          tester,
        ) async {
          await tester.pumpGastro(
            const TermsOfServiceScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
          );
          expect(tester.takeException(), isNull);
        });

        testWidgets('PublicAccountDeletionInfoScreen (${loc.languageCode})', (
          tester,
        ) async {
          await tester.pumpGastro(
            const PublicAccountDeletionInfoScreen(),
            size: compactSize,
            textScale: textScale200,
            locale: loc,
            overrides: [
              authControllerProvider.overrideWith(
                () => _FixedAuthController(const AuthState.guest()),
              ),
            ],
          );
          expect(tester.takeException(), isNull);
        });
      }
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
