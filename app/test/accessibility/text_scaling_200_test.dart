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
import 'package:gastrogit/features/explore/presentation/explore_shell_placeholder_screen.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/profile_screen.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_placeholder_screen.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:gastrogit/features/settings/presentation/settings_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    });

    group('Phase 3 Screens at 200% Text Scaling', () {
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

      testWidgets('ExploreShellPlaceholderScreen', (tester) async {
        await tester.pumpGastro(
          const ExploreShellPlaceholderScreen(),
          size: compactSize,
          textScale: textScale200,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('MyRecipesPlaceholderScreen', (tester) async {
        await tester.pumpGastro(
          const MyRecipesPlaceholderScreen(),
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
    });
  });
}

class _FixedAuthController extends AuthController {
  _FixedAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}
