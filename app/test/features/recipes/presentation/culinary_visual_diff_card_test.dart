import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('CulinaryVisualDiffCard', () {
    const guanciale100 = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 100, unitCode: 'g'),
    );
    const guanciale150 = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
    );

    const granaPadano = IngredientView(
      slug: 'grana-padano',
      name: 'Grana Padano',
      quantity: QuantityView(amount: 20, unitCode: 'g'),
    );

    final sampleDiff = CulinaryVisualDiff(
      ingredientShifts: [
        IngredientShift.quantityChanged(
          before: guanciale100,
          after: guanciale150,
          deltaPercent: 50.0,
        ),
        IngredientShift.added(granaPadano),
      ],
      techniqueDeltas: [
        TechniqueDelta.modified(
          stepId: 'step-1',
          stepNumber: 1,
          badges: const [
            TempDelta(
              TemperatureView(degrees: 180, unit: TemperatureUnitView.c),
              TemperatureView(degrees: 160, unit: TemperatureUnitView.c),
            ),
            TimingDelta(480, 600),
          ],
        ),
      ],
      metadataDeltas: const [MetadataDelta(field: 'servings', from: 2, to: 4)],
    );

    testWidgets(
      'renders ingredient shifts, technique deltas, and metadata deltas with symbols',
      (tester) async {
        await tester.pumpGastro(
          Scaffold(
            body: CulinaryVisualDiffCard(
              diff: sampleDiff,
              parentShortHash: 'a1b2c3d',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Section titles
        expect(find.text('Ingredient Shifts'), findsOneWidget);
        expect(find.text('Technique Deltas'), findsOneWidget);
        expect(find.text('Recipe Details'), findsOneWidget);

        // Ingredient shifts
        expect(find.textContaining('+ Guanciale'), findsOneWidget);
        expect(find.textContaining('+50%'), findsOneWidget);
        expect(find.textContaining('+ Grana Padano'), findsOneWidget);

        // Technique badges
        expect(find.textContaining('180°C → 160°C'), findsOneWidget);
        expect(find.textContaining('8 min → 10 min'), findsOneWidget);

        // Metadata chip
        expect(find.textContaining('servings: 2 → 4'), findsOneWidget);
      },
    );

    testWidgets('collapsible behavior hides and shows content on tap', (
      tester,
    ) async {
      await tester.pumpGastro(
        Scaffold(
          body: SingleChildScrollView(
            child: CulinaryVisualDiffCard(
              diff: sampleDiff,
              initiallyExpanded: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Content initially collapsed
      expect(find.text('Ingredient Shifts'), findsNothing);

      // Tap header to expand
      await tester.tap(find.textContaining('What changed?'));
      await tester.pumpAndSettle();

      expect(find.text('Ingredient Shifts'), findsOneWidget);
    });

    testWidgets(
      'renders cover photo updated badge when coverPhotoChanged is true alone',
      (tester) async {
        await tester.pumpGastro(
          const Scaffold(
            body: CulinaryVisualDiffCard(
              diff: CulinaryVisualDiff(coverPhotoChanged: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cover photo updated'), findsOneWidget);
        expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
        expect(find.text('Ingredient Shifts'), findsNothing);
        expect(find.text('Technique Deltas'), findsNothing);
        expect(find.text('Recipe Details'), findsNothing);
      },
    );
  });
}
