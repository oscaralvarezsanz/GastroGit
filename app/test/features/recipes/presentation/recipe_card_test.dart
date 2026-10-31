import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  final testRecipe = RecipeSummary(
    id: 'rec-1',
    ownerId: 'user-1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
    isPublic: true,
    defaultBranchId: 'branch-main',
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
  );

  final privateRecipe = testRecipe.copyWith(
    name: 'Secreto Familiar',
    slug: 'secreto-familiar',
    isPublic: false,
    description: null,
  );

  group('RecipeCard', () {
    testWidgets(
      'renders dish title, address, description, chef chip and relative time',
      (tester) async {
        await tester.pumpGastro(RecipeCard(recipe: testRecipe));

        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.byType(RecipeAddress), findsOneWidget);
        expect(
          find.text(
            'Auténtica carbonara romana con guanciale y pecorino romano.',
          ),
          findsOneWidget,
        );
        expect(find.byType(ChefChip), findsOneWidget);
        expect(find.byType(VisibilityBadge), findsNothing);
      },
    );

    testWidgets('shows VisibilityBadge when showVisibility is true', (
      tester,
    ) async {
      await tester.pumpGastro(
        RecipeCard(recipe: testRecipe, showVisibility: true),
      );

      expect(find.byType(VisibilityBadge), findsOneWidget);
      expect(find.text('Public'), findsOneWidget);
    });

    testWidgets(
      'shows private VisibilityBadge for private recipe when showVisibility is true',
      (tester) async {
        await tester.pumpGastro(
          RecipeCard(recipe: privateRecipe, showVisibility: true),
        );

        expect(find.byType(VisibilityBadge), findsOneWidget);
        expect(find.text('Private'), findsOneWidget);
        expect(find.text('Secreto Familiar'), findsOneWidget);
      },
    );

    testWidgets('fires onTap when card body is tapped', (tester) async {
      var cardTapped = false;
      await tester.pumpGastro(
        RecipeCard(recipe: testRecipe, onTap: () => cardTapped = true),
      );

      await tester.tap(find.text('Carbonara Clásica'));
      expect(cardTapped, isTrue);
    });

    testWidgets(
      'fires onOwnerTap when owner handle in RecipeAddress is tapped',
      (tester) async {
        var ownerTapped = false;
        await tester.pumpGastro(
          RecipeCard(recipe: testRecipe, onOwnerTap: () => ownerTapped = true),
        );

        await tester.tap(find.text('oscar').first);
        expect(ownerTapped, isTrue);
      },
    );

    testWidgets(
      'survives TextScaler.linear(2.0) on 375x667 viewport without overflow',
      (tester) async {
        await tester.pumpGastro(
          RecipeCard(recipe: testRecipe, showVisibility: true),
          size: const Size(375, 667),
          textScale: 2.0,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Carbonara Clásica'), findsOneWidget);
      },
    );
  });
}
