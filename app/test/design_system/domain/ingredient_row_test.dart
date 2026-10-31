import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/domain/ingredient_row.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('IngredientRow', () {
    testWidgets('renders quantity, name, and preparation', (tester) async {
      const ingredient = IngredientView(
        slug: 'guanciale',
        name: 'Guanciale',
        quantity: QuantityView(amount: 150, unitCode: 'g'),
        preparation: 'cut into strips',
      );

      await tester.pumpGastro(const IngredientRow(ingredient: ingredient));

      expect(find.text('150\u00A0g'), findsOneWidget);
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.text('cut into strips'), findsOneWidget);
    });

    testWidgets('anchor ingredient shows anchor icon and semantics label', (
      tester,
    ) async {
      const ingredient = IngredientView(
        slug: 'spaghetti',
        name: 'Spaghetti',
        quantity: QuantityView(amount: 320, unitCode: 'g'),
        anchor: true,
      );

      await tester.pumpGastro(const IngredientRow(ingredient: ingredient));

      expect(find.byIcon(Icons.anchor_rounded), findsOneWidget);

      // Verify semantics contains "Anchor ingredient"
      expect(
        find.bySemanticsLabel(
          RegExp('Anchor ingredient', caseSensitive: false),
        ),
        findsOneWidget,
      );
    });

    testWidgets('optional ingredient shows GgChip with optional text', (
      tester,
    ) async {
      const ingredient = IngredientView(
        slug: 'grana-padano',
        name: 'Grana Padano',
        quantity: QuantityView(amount: 20, unitCode: 'g'),
        optional: true,
      );

      await tester.pumpGastro(const IngredientRow(ingredient: ingredient));

      expect(find.byType(GgChip), findsOneWidget);
      expect(find.text('optional'), findsOneWidget);
    });

    testWidgets('fires onTap when clicked and has min height 48', (
      tester,
    ) async {
      bool tapped = false;
      const ingredient = IngredientView(
        slug: 'pecorino',
        name: 'Pecorino Romano',
        quantity: QuantityView(amount: 50, unitCode: 'g'),
      );

      await tester.pumpGastro(
        IngredientRow(ingredient: ingredient, onTap: () => tapped = true),
      );

      final renderBox =
          tester.renderObject(find.byType(IngredientRow)) as RenderBox;
      expect(renderBox.size.height, greaterThanOrEqualTo(48.0));

      await tester.tap(find.byType(IngredientRow));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('renders Baker\'s percentage badge when provided', (tester) async {
      const ingredient = IngredientView(
        slug: 'spaghetti',
        name: 'Spaghetti',
        quantity: QuantityView(amount: 320, unitCode: 'g'),
        anchor: true,
      );

      await tester.pumpGastro(
        const IngredientRow(
          ingredient: ingredient,
          bakersPercentage: 100.0,
        ),
      );

      expect(find.text('100%'), findsOneWidget);

      const guanciale = IngredientView(
        slug: 'guanciale',
        name: 'Guanciale',
        quantity: QuantityView(amount: 150, unitCode: 'g'),
      );

      await tester.pumpGastro(
        const IngredientRow(
          ingredient: guanciale,
          bakersPercentage: 46.9,
        ),
      );

      expect(find.text('46.9%'), findsOneWidget);
    });
  });
}
