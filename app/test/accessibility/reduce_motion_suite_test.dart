import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/tokens/gastro_motion.dart';

import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_controller.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/history/recipe_history_screen.dart';
import 'package:gastrogit/features/recipes/presentation/recipe_detail_screen.dart';

import '../helpers/phase4_test_fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Reduce Motion Suite (ADR-017 §7)', () {
    group('GastroMotion.of', () {
      testWidgets('returns standard motion when disableAnimations is false', (
        tester,
      ) async {
        late GastroMotion motion;
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              motion = GastroMotion.of(context);
              return const SizedBox();
            },
          ),
          disableAnimations: false,
        );

        expect(motion.fast, const Duration(milliseconds: 120));
        expect(motion.base, const Duration(milliseconds: 200));
        expect(motion.slow, const Duration(milliseconds: 320));
      });

      testWidgets('returns zero motion when disableAnimations is true', (
        tester,
      ) async {
        late GastroMotion motion;
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              motion = GastroMotion.of(context);
              return const SizedBox();
            },
          ),
          disableAnimations: true,
        );

        expect(motion.fast, Duration.zero);
        expect(motion.base, Duration.zero);
        expect(motion.slow, Duration.zero);
      });
    });

    group('GgSkeleton', () {
      testWidgets(
        'has running animation loop when disableAnimations is false',
        (tester) async {
          await tester.pumpGastro(
            const GgSkeleton.box(width: 100, height: 20),
            disableAnimations: false,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isTrue);
        },
      );

      testWidgets('stops animation loop when disableAnimations is true', (
        tester,
      ) async {
        await tester.pumpGastro(
          const GgSkeleton.box(width: 100, height: 20),
          disableAnimations: true,
          settle: false,
        );

        expect(tester.hasRunningAnimations, isFalse);
      });
    });

    group('GgLoadingIndicator', () {
      testWidgets(
        'is indeterminate and animates when disableAnimations is false',
        (tester) async {
          await tester.pumpGastro(
            const GgLoadingIndicator(),
            disableAnimations: false,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isTrue);
          final cpi = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(cpi.value, isNull);
        },
      );

      testWidgets(
        'is determinate (0.75) and stops animating when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const GgLoadingIndicator(),
            disableAnimations: true,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isFalse);
          final cpi = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(cpi.value, 0.75);
        },
      );
    });

    group('Overlays with reduce motion', () {
      testWidgets(
        'showGgDialog shows without running animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showGgDialog<void>(
                    context: context,
                    title: 'Dialog Title',
                    content: const Text('Dialog body message.'),
                    primaryAction: const Text('OK'),
                  );
                });
                return const SizedBox();
              },
            ),
            disableAnimations: true,
            settle: false,
          );

          await tester.pump();

          expect(find.text('Dialog Title'), findsOneWidget);
          expect(find.text('Dialog body message.'), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'showGgBottomSheet shows without running animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showGgBottomSheet<void>(
                    context: context,
                    title: 'Sheet Title',
                    builder: (ctx) => const Text('Sheet body message.'),
                  );
                });
                return const SizedBox();
              },
            ),
            disableAnimations: true,
            settle: false,
          );

          await tester.pump();

          expect(find.text('Sheet Title'), findsOneWidget);
          expect(find.text('Sheet body message.'), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    });

    group('Phase 4 screens with reduce motion', () {
      testWidgets(
        'ExploreScreen has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const ExploreScreen(),
            disableAnimations: true,
            settle: false,
            overrides: [
              exploreRepositoryProvider.overrideWithValue(
                FakeExploreRepository(),
              ),
            ],
          );

          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'RecipeDetailScreen has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const RecipeDetailScreen(owner: 'oscar', slug: 'carbonara-clasica'),
            disableAnimations: true,
            settle: false,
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

          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'RecipeHistoryScreen has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const RecipeHistoryScreen(
              owner: 'oscar',
              slug: 'carbonara-clasica',
            ),
            disableAnimations: true,
            settle: false,
            overrides: [
              commitsRepositoryProvider.overrideWithValue(
                FakeCommitsRepository(),
              ),
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );

          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'showVariantSwitcher has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showVariantSwitcher(
                    context,
                    owner: 'oscar',
                    slug: 'carbonara-clasica',
                    activeBranch: branchMain,
                    isOwner: true,
                    currentCommitHash: 'a3f8a80123456789',
                  );
                });
                return const SizedBox();
              },
            ),
            disableAnimations: true,
            settle: false,
            overrides: [
              branchesRepositoryProvider.overrideWithValue(
                FakeBranchesRepository(),
              ),
            ],
          );

          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'ForceUpdateScreen has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const ForceUpdateScreen(
              currentVersionOverride: '1.0.0',
              minVersionOverride: '2.0.0',
              latestVersionOverride: '2.1.0',
            ),
            disableAnimations: true,
            settle: false,
            overrides: [
              clientPolicyControllerProvider.overrideWith(
                () => _FixedClientPolicyController(
                  const ClientCompatibilityState.compatible(),
                ),
              ),
            ],
          );
          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'BlockedChefsScreen has zero animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const BlockedChefsScreen(),
            disableAnimations: true,
            settle: false,
            overrides: [
              blockedChefsControllerProvider.overrideWith(
                () => _FixedBlockedChefsController(const []),
              ),
            ],
          );
          await tester.pump();
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    });
  });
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
