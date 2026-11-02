import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/inputs/gg_select.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart';

void main() {
  const initialIngredient = IngredientView(
    slug: 'guanciale',
    name: 'Guanciale',
    quantity: QuantityView(amount: 150, unitCode: 'g'),
    anchor: true,
  );

  Widget buildRow({
    required IngredientView ingredient,
    required ValueChanged<IngredientView> onChanged,
    required VoidCallback onDelete,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: IngredientEditorRow(
            ingredient: ingredient,
            onChanged: onChanged,
            onDelete: onDelete,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders GgSelect for unit selector and updates unit on selection',
    (tester) async {
      IngredientView current = initialIngredient;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => buildRow(
            ingredient: current,
            onChanged: (updated) => setState(() => current = updated),
            onDelete: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GgSelect<String>), findsOneWidget);
      expect(find.text('g'), findsOneWidget);

      // Tap to open GgSelect
      await tester.tap(find.byType(GgSelect<String>));
      await tester.pumpAndSettle();

      // Select Kilograms (kg)
      expect(find.text('kg'), findsWidgets);
      await tester.tap(find.text('kg').last);
      await tester.pumpAndSettle();

      expect(current.quantity.unitCode, 'kg');
    },
  );
}
