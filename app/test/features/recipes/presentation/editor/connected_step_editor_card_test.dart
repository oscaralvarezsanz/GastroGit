import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_coverage_bar.dart';

void main() {
  const guanciale = IngredientView(
    slug: 'guanciale',
    name: 'Guanciale',
    quantity: QuantityView(amount: 150, unitCode: 'g'),
  );

  const pecorino = IngredientView(
    slug: 'pecorino',
    name: 'Pecorino Romano',
    quantity: QuantityView(amount: 50, unitCode: 'g'),
  );

  Widget wrapWithTheme(Widget child) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('IngredientCoverageBar', () {
    testWidgets('shows success message when all ingredients are used', (
      tester,
    ) async {
      const step = StepView(
        id: 's1',
        number: 1,
        instruction: 'Crisp @guanciale and mix with @pecorino.',
      );

      await tester.pumpWidget(
        wrapWithTheme(
          const IngredientCoverageBar(
            ingredients: [guanciale, pecorino],
            steps: [step],
          ),
        ),
      );

      expect(
        find.text('All ingredients mentioned in cooking steps'),
        findsOneWidget,
      );
    });

    testWidgets('shows warning hint when ingredients are unused in steps', (
      tester,
    ) async {
      const step = StepView(
        id: 's1',
        number: 1,
        instruction: 'Crisp @guanciale in pan.',
      );

      await tester.pumpWidget(
        wrapWithTheme(
          const IngredientCoverageBar(
            ingredients: [guanciale, pecorino],
            steps: [step],
          ),
        ),
      );

      expect(
        find.textContaining('Not yet mentioned in any step'),
        findsOneWidget,
      );
      expect(find.textContaining('Pecorino Romano'), findsOneWidget);
    });
  });

  group('ConnectedStepEditorCard', () {
    const step1 = StepView(id: 'step-1', number: 1, instruction: 'Cut strips.');

    testWidgets(
      'tapping quick-insert chip + @guanciale inserts token into instruction',
      (tester) async {
        StepView? updated;
        await tester.pumpWidget(
          wrapWithTheme(
            ConnectedStepEditorCard(
              step: step1,
              availableIngredients: const [guanciale, pecorino],
              onChanged: (val) => updated = val,
              onDelete: () {},
              canMoveUp: false,
              canMoveDown: true,
            ),
          ),
        );

        final chipFinder = find.text('+ @guanciale');
        expect(chipFinder, findsOneWidget);

        await tester.tap(chipFinder);
        await tester.pump();

        expect(updated, isNotNull);
        expect(updated!.instruction, contains('@guanciale'));
      },
    );

    testWidgets(
      'typing temperature and timer auto-populates structured fields',
      (tester) async {
        StepView? updated;
        await tester.pumpWidget(
          wrapWithTheme(
            ConnectedStepEditorCard(
              step: step1,
              availableIngredients: const [guanciale],
              onChanged: (val) => updated = val,
              onDelete: () {},
            ),
          ),
        );

        final textField = find.byType(TextField);
        await tester.enterText(textField, 'Bake at 200°C for [35 min]');
        await tester.pump();

        expect(updated, isNotNull);
        expect(updated!.durationSeconds, 2100);
        expect(updated!.temperature?.degrees, 200);
        expect(updated!.temperature?.unit, TemperatureUnitView.c);
      },
    );

    testWidgets('delete button calls onDelete', (tester) async {
      var deleted = false;
      await tester.pumpWidget(
        wrapWithTheme(
          ConnectedStepEditorCard(
            step: step1,
            availableIngredients: const [guanciale],
            onChanged: (_) {},
            onDelete: () => deleted = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();

      expect(deleted, isTrue);
    });
  });
}
