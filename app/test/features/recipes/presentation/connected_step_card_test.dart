import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/connected_step_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('ConnectedStepCard', () {
    const spaghetti1x = IngredientView(
      slug: 'spaghetti',
      name: 'Spaghetti',
      quantity: QuantityView(amount: 320, unitCode: 'g'),
      anchor: true,
    );

    const guanciale = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
    );

    const step = StepView(
      id: 'step-1',
      number: 1,
      instruction: 'Boil @spaghetti for [9 min] at 100°C with @guanciale',
      durationSeconds: 540,
    );

    testWidgets(
      'renders ingredient mentions, timers, and temperatures as inline pills',
      (tester) async {
        IngredientView? tappedIngredient;

        await tester.pumpGastro(
          Scaffold(
            body: ConnectedStepCard(
              step: step,
              currentIngredients: const [spaghetti1x, guanciale],
              onIngredientTap: (ing) => tappedIngredient = ing,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Should render step number 1
        expect(find.text('1'), findsOneWidget);

        // Spaghetti mention with quantity
        expect(find.textContaining('@Spaghetti · 320'), findsOneWidget);
        // Guanciale mention with quantity
        expect(find.textContaining('@Guanciale · 150'), findsOneWidget);
        // Timer pill
        expect(find.textContaining('⏱ 9 m'), findsOneWidget);
        // Temperature pill
        expect(find.textContaining('🌡 100°C'), findsOneWidget);

        // Tapping ingredient pill triggers callback
        await tester.tap(find.textContaining('@Spaghetti'));
        await tester.pump();
        expect(tappedIngredient, equals(spaghetti1x));
      },
    );

    testWidgets(
      'updates inline mention quantities when ingredients list scales from 1x to 2x',
      (tester) async {
        const spaghetti2x = IngredientView(
          slug: 'spaghetti',
          name: 'Spaghetti',
          quantity: QuantityView(amount: 640, unitCode: 'g'),
          anchor: true,
        );

        await tester.pumpGastro(
          const Scaffold(
            body: ConnectedStepCard(
              step: step,
              currentIngredients: [spaghetti2x, guanciale],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Spaghetti quantity is now doubled to 640
        expect(find.textContaining('@Spaghetti · 640'), findsOneWidget);
      },
    );

    testWidgets('handles unresolved ingredient mentions gracefully', (
      tester,
    ) async {
      const unresolvedStep = StepView(
        id: 'step-2',
        number: 2,
        instruction: 'Add a pinch of @unknown-spice',
      );

      await tester.pumpGastro(
        const Scaffold(
          body: ConnectedStepCard(
            step: unresolvedStep,
            currentIngredients: [spaghetti1x],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Displays fallback raw slug
      expect(find.textContaining('@unknown-spice'), findsOneWidget);
    });
  });
}
