import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _sampleDiff = CulinaryVisualDiff(
  ingredientShifts: const [
    IngredientShift(
      kind: IngredientShiftKind.swapped,
      symbol: '⇄',
      before: IngredientView(
        slug: 'pancetta',
        name: 'Pancetta',
        quantity: QuantityView(amount: 100, unitCode: 'g'),
      ),
      after: IngredientView(
        slug: 'guanciale',
        name: 'Guanciale',
        quantity: QuantityView(amount: 150, unitCode: 'g'),
      ),
    ),
    IngredientShift(
      kind: IngredientShiftKind.increased,
      symbol: '+',
      before: IngredientView(
        slug: 'pecorino-romano',
        name: 'Pecorino Romano',
        quantity: QuantityView(amount: 40, unitCode: 'g'),
      ),
      after: IngredientView(
        slug: 'pecorino-romano',
        name: 'Pecorino Romano',
        quantity: QuantityView(amount: 50, unitCode: 'g'),
      ),
      deltaPercent: 25.0,
    ),
    IngredientShift(
      kind: IngredientShiftKind.removed,
      symbol: '−',
      before: IngredientView(
        slug: 'cream',
        name: 'Heavy Cream',
        quantity: QuantityView(amount: 50, unitCode: 'ml'),
      ),
    ),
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
  metadataDeltas: const [
    MetadataDelta(field: 'servings', from: 2, to: 4),
    MetadataDelta(field: 'cookTimeMinutes', from: 10, to: 15),
  ],
);

@widgetbook.UseCase(
  name: 'CulinaryVisualDiffCard',
  type: CulinaryVisualDiffCard,
  path: '[Features]/Recipes',
)
Widget culinaryVisualDiffCardUseCase(BuildContext context) {
  return Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CulinaryVisualDiffCard(diff: _sampleDiff),
        ),
      ),
    ),
  );
}
