import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/display_scaling_service.dart';

void main() {
  group('DisplayScalingService (ADR-019 §5)', () {
    test(
      'scaleByMultiplier scales servings and measured ingredients proportionally',
      () {
        const snapshot = RecipeSnapshotView(
          metadata: CookingMetadataView(
            servings: 4,
            prepTimeMinutes: 15,
            cookTimeMinutes: 20,
            difficulty: 'medium',
          ),
          ingredients: [
            IngredientView(
              slug: 'spaghetti',
              name: 'Spaghetti',
              quantity: QuantityView(amount: 320, unitCode: 'g'),
              anchor: true,
            ),
            IngredientView(
              slug: 'black-pepper',
              name: 'Black pepper',
              quantity: QuantityView(unitCode: 'to_taste'),
            ),
          ],
          steps: [],
        );

        final scaled = DisplayScalingService.scaleByMultiplier(snapshot, 2.0);

        expect(scaled.metadata.servings, equals(8));

        final scaledSpaghetti = scaled.ingredients.firstWhere(
          (i) => i.slug == 'spaghetti',
        );
        expect(scaledSpaghetti.quantity.amount, equals(640.0));
        expect(scaledSpaghetti.quantity.unitCode, equals('g'));

        final pepper = scaled.ingredients.firstWhere(
          (i) => i.slug == 'black-pepper',
        );
        expect(pepper.quantity.amount, isNull);
        expect(pepper.quantity.unitCode, equals('to_taste'));
      },
    );

    test('scaleByMultiplier rejects zero or negative multiplier', () {
      const snapshot = RecipeSnapshotView(
        metadata: CookingMetadataView(servings: 4, difficulty: 'easy'),
        ingredients: [],
        steps: [],
      );

      expect(
        () => DisplayScalingService.scaleByMultiplier(snapshot, 0),
        throwsArgumentError,
      );
      expect(
        () => DisplayScalingService.scaleByMultiplier(snapshot, -1.5),
        throwsArgumentError,
      );
    });

    test(
      'computeBakersPercentages calculates mass percentages relative to anchor',
      () {
        const ingredients = [
          IngredientView(
            slug: 'spaghetti',
            name: 'Spaghetti',
            quantity: QuantityView(amount: 320, unitCode: 'g'),
            anchor: true,
          ),
          IngredientView(
            slug: 'guanciale',
            name: 'Guanciale',
            quantity: QuantityView(amount: 160, unitCode: 'g'),
          ),
          IngredientView(
            slug: 'black-pepper',
            name: 'Black pepper',
            quantity: QuantityView(unitCode: 'to_taste'),
          ),
        ];

        final percentages = DisplayScalingService.computeBakersPercentages(
          ingredients,
        );

        expect(percentages['spaghetti'], equals(100.0));
        expect(percentages['guanciale'], equals(50.0));
        expect(percentages.containsKey('black-pepper'), isFalse);
      },
    );

    test('computeBakersPercentages returns empty map if no anchor exists', () {
      const ingredients = [
        IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 160, unitCode: 'g'),
        ),
      ];

      expect(
        DisplayScalingService.computeBakersPercentages(ingredients),
        isEmpty,
      );
    });
  });
}
