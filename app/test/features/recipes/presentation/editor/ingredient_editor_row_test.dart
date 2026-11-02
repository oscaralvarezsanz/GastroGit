import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/inputs/gg_select.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart';

void main() {
  Widget buildTestWidget({
    required IngredientView ingredient,
    required ValueChanged<IngredientView> onChanged,
    required VoidCallback onDelete,
    bool isDuplicateSlug = false,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: IngredientEditorRow(
          ingredient: ingredient,
          onChanged: onChanged,
          onDelete: onDelete,
          isDuplicateSlug: isDuplicateSlug,
        ),
      ),
    );
  }

  group('IngredientEditorRow', () {
    const defaultIngredient = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
      preparation: 'cut into thick strips',
      anchor: true,
      optional: false,
    );

    testWidgets('renders fields for amount, unit, name, prep and flags', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          ingredient: defaultIngredient,
          onChanged: (_) {},
          onDelete: () {},
        ),
      );

      expect(find.text('150'), findsOneWidget);
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.text('cut into thick strips'), findsOneWidget);
      expect(find.text('⚖️ Anchor'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);
    });

    testWidgets('shows duplicate slug warning when isDuplicateSlug is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          ingredient: defaultIngredient,
          onChanged: (_) {},
          onDelete: () {},
          isDuplicateSlug: true,
        ),
      );

      expect(find.textContaining('Duplicate'), findsOneWidget);
    });

    testWidgets('changing unit to to_taste disables/clears amount field', (
      tester,
    ) async {
      IngredientView? updated;
      await tester.pumpWidget(
        buildTestWidget(
          ingredient: defaultIngredient,
          onChanged: (val) => updated = val,
          onDelete: () {},
        ),
      );

      // Open unit select
      await tester.tap(find.byType(GgSelect<String>));
      await tester.pumpAndSettle();

      // Scroll down in menu to find to_taste
      final toTasteItem = find.byKey(const ValueKey('gg_select_item_to_taste'));
      await tester.scrollUntilVisible(
        toTasteItem,
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(toTasteItem, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(updated, isNotNull);
      expect(updated!.quantity.unitCode, 'to_taste');
      expect(updated!.quantity.amount, isNull);
      // anchor is automatically cleared if changed to to_taste
      expect(updated!.anchor, isFalse);
    });

    testWidgets('toggling anchor on non-optional ingredient sets anchor true', (
      tester,
    ) async {
      IngredientView? updated;
      const nonAnchor = IngredientView(
        slug: 'pecorino',
        name: 'Pecorino Romano',
        quantity: QuantityView(amount: 50, unitCode: 'g'),
        anchor: false,
        optional: false,
      );

      await tester.pumpWidget(
        buildTestWidget(
          ingredient: nonAnchor,
          onChanged: (val) => updated = val,
          onDelete: () {},
        ),
      );

      await tester.tap(find.text('⚖️ Anchor'));
      await tester.pump();

      expect(updated, isNotNull);
      expect(updated!.anchor, isTrue);
      expect(updated!.optional, isFalse);
    });

    testWidgets('anchor chip is disabled when ingredient is optional', (
      tester,
    ) async {
      var changed = false;
      const optionalIngredient = IngredientView(
        slug: 'black-pepper',
        name: 'Black pepper',
        quantity: QuantityView(amount: 5, unitCode: 'g'),
        optional: true,
      );

      await tester.pumpWidget(
        buildTestWidget(
          ingredient: optionalIngredient,
          onChanged: (_) => changed = true,
          onDelete: () {},
        ),
      );

      await tester.tap(find.text('⚖️ Anchor'));
      await tester.pump();

      expect(changed, isFalse);
    });

    testWidgets('delete button invokes onDelete callback', (tester) async {
      var deleted = false;
      await tester.pumpWidget(
        buildTestWidget(
          ingredient: defaultIngredient,
          onChanged: (_) {},
          onDelete: () => deleted = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();

      expect(deleted, isTrue);
    });
  });
}
