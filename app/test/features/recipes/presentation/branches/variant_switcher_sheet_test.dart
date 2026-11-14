import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class MockBranchesRepository extends Mock implements BranchesRepository {}

void main() {
  group('VariantSwitcherSheet', () {
    late MockBranchesRepository mockBranchesRepo;

    const mainBranch = BranchView(name: 'main', isDefault: true, laneIndex: 0);
    const pepperBranch = BranchView(
      name: 'exp/more-pepper',
      isDefault: false,
      laneIndex: 1,
    );
    const granaBranch = BranchView(
      name: 'exp/grana-padano-40',
      isDefault: false,
      laneIndex: 2,
    );

    setUp(() {
      mockBranchesRepo = MockBranchesRepository();
    });

    testWidgets(
      'lists variants with original badge and hides delete on default branch',
      (tester) async {
        when(
          () => mockBranchesRepo.listBranches(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer(
          (_) async => const Ok([mainBranch, pepperBranch, granaBranch]),
        );

        await tester.pumpGastro(
          Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    showVariantSwitcher(
                      context,
                      owner: 'oscar',
                      slug: 'carbonara-clasica',
                      activeBranch: mainBranch,
                      isOwner: true,
                      currentCommitHash: 'a1b2c3d',
                    );
                  },
                  child: const Text('Open Switcher'),
                );
              },
            ),
          ),
          overrides: [
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          ],
        );

        await tester.tap(find.text('Open Switcher'));
        await tester.pumpAndSettle();

        expect(find.text('Recipe Variants'), findsOneWidget);
        expect(find.text('Original'), findsOneWidget);
        expect(find.text('Main base version of this recipe'), findsOneWidget);
        expect(find.text('More pepper'), findsOneWidget);
        expect(find.text('Grana padano 40'), findsOneWidget);
        expect(find.text('main'), findsWidgets);
        expect(find.text('exp/more-pepper'), findsOneWidget);
        expect(find.text('exp/grana-padano-40'), findsOneWidget);

        // Verify delete button count: 2 (for pepper and grana), NONE for main
        final deleteButtons = find.byType(GgIconButton);
        expect(deleteButtons, findsNWidgets(2));

        // Owner sees "Start a new Variant" CTA
        expect(
          find.widgetWithText(GgButton, 'Start a new Variant'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'hides delete buttons and start variant CTA for guests / non-owners',
      (tester) async {
        when(
          () => mockBranchesRepo.listBranches(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara-clasica',
          ),
        ).thenAnswer(
          (_) async => const Ok([mainBranch, pepperBranch, granaBranch]),
        );

        await tester.pumpGastro(
          Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    showVariantSwitcher(
                      context,
                      owner: 'oscar',
                      slug: 'carbonara-clasica',
                      activeBranch: mainBranch,
                      isOwner: false,
                      currentCommitHash: 'a1b2c3d',
                    );
                  },
                  child: const Text('Open Switcher'),
                );
              },
            ),
          ),
          overrides: [
            branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
          ],
        );

        await tester.tap(find.text('Open Switcher'));
        await tester.pumpAndSettle();

        // Guest: NO delete buttons and NO start a new variant CTA
        expect(find.byType(GgIconButton), findsNothing);
        expect(
          find.widgetWithText(GgButton, 'Start a new Variant'),
          findsNothing,
        );
      },
    );

    testWidgets('confirming deletion calls repository and removes branch', (
      tester,
    ) async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer((_) async => const Ok([mainBranch, pepperBranch]));

      when(
        () => mockBranchesRepo.deleteBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          branchName: 'exp/more-pepper',
        ),
      ).thenAnswer((_) async => const Ok(null));

      await tester.pumpGastro(
        Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showVariantSwitcher(
                    context,
                    owner: 'oscar',
                    slug: 'carbonara-clasica',
                    activeBranch: mainBranch,
                    isOwner: true,
                    currentCommitHash: 'a1b2c3d',
                  );
                },
                child: const Text('Open Switcher'),
              );
            },
          ),
        ),
        overrides: [
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
        ],
      );

      await tester.tap(find.text('Open Switcher'));
      await tester.pumpAndSettle();

      final deleteButton = find.byType(GgIconButton).first;
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      expect(find.text('Delete variant?'), findsOneWidget);

      final confirmDelete = find.widgetWithText(GgButton, 'Delete variant');
      expect(confirmDelete, findsOneWidget);
      await tester.tap(confirmDelete);
      await tester.pumpAndSettle();

      verify(
        () => mockBranchesRepo.deleteBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          branchName: 'exp/more-pepper',
        ),
      ).called(1);

      expect(find.text('exp/more-pepper'), findsNothing);
    });
  });
}
