import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class MockBranchesRepository extends Mock implements BranchesRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      CreateBranchRequest(name: 'fallback', sourceCommitId: 'c1'),
    );
  });

  group('CreateVariantSheet', () {
    late MockBranchesRepository mockBranchesRepo;

    setUp(() {
      mockBranchesRepo = MockBranchesRepository();
    });

    testWidgets('displays source iteration and generates live slug preview from input', (tester) async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: any(named: 'ownerHandle'),
          recipeSlug: any(named: 'recipeSlug'),
        ),
      ).thenAnswer((_) async => const Ok([]));

      await tester.pumpGastro(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showCreateVariantSheet(
                  context,
                  owner: 'oscar',
                  slug: 'carbonara-clasica',
                  sourceCommitId: 'a3f8a80123456789',
                  sourceBranchName: 'main',
                );
              },
              child: const Text('Open Sheet'),
            );
          },
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Start a new Variant'), findsOneWidget);
      expect(find.textContaining('a3f8a80'), findsOneWidget);
      expect(find.textContaining('main'), findsOneWidget);

      // Enter experiment description
      final inputFinder = find.byType(GgTextField).first;
      await tester.enterText(inputFinder, 'More Black Pepper');
      await tester.pumpAndSettle();

      expect(find.text('exp/more-black-pepper'), findsOneWidget);
    });

    testWidgets('tapping culinary preset updates input and preview', (tester) async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: any(named: 'ownerHandle'),
          recipeSlug: any(named: 'recipeSlug'),
        ),
      ).thenAnswer((_) async => const Ok([]));

      await tester.pumpGastro(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showCreateVariantSheet(
                  context,
                  owner: 'oscar',
                  slug: 'carbonara-clasica',
                  sourceCommitId: 'a3f8a80',
                  sourceBranchName: 'main',
                );
              },
              child: const Text('Open Sheet'),
            );
          },
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // Tap preset chip "🌶 Spicier"
      final presetChip = find.widgetWithText(GgChip, '🌶 Spicier');
      expect(presetChip, findsOneWidget);
      await tester.tap(presetChip);
      await tester.pumpAndSettle();

      expect(find.text('exp/spicier'), findsOneWidget);
    });

    testWidgets('submits branch creation and displays conflict error on 409', (tester) async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: any(named: 'ownerHandle'),
          recipeSlug: any(named: 'recipeSlug'),
        ),
      ).thenAnswer((_) async => const Ok([]));

      when(
        () => mockBranchesRepo.createBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          request: any(named: 'request'),
        ),
      ).thenAnswer(
        (_) async => const Err(ConflictFailure('Branch already exists')),
      );

      await tester.pumpGastro(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showCreateVariantSheet(
                  context,
                  owner: 'oscar',
                  slug: 'carbonara-clasica',
                  sourceCommitId: 'a3f8a80',
                  sourceBranchName: 'main',
                );
              },
              child: const Text('Open Sheet'),
            );
          },
        ),
        overrides: [
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
        ],
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(GgTextField).first, 'Spicier');
      await tester.pumpAndSettle();

      final createButton = find.widgetWithText(GgButton, 'Create Variant');
      expect(createButton, findsOneWidget);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      expect(
        find.text('A variant with this name already exists'),
        findsOneWidget,
      );
    });
  });
}
