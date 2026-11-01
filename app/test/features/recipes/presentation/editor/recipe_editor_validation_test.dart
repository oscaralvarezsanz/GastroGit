import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_validation.dart';

void main() {
  group(
    'RecipeEditorValidation (ADR-006..ADR-009 live snapshot invariants)',
    () {
      const validMetadata = CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: 'easy',
      );

      const validIngredient = IngredientView(
        slug: 'guanciale',
        name: 'Guanciale',
        quantity: QuantityView(amount: 150, unitCode: 'g'),
        anchor: true,
      );

      const validStep = StepView(
        id: 'step-1',
        number: 1,
        instruction: 'Cut @guanciale into strips.',
      );

      const validSnapshot = RecipeSnapshotView(
        metadata: validMetadata,
        ingredients: [validIngredient],
        steps: [validStep],
      );

      test(
        'valid snapshot in create mode with non-empty name produces no errors',
        () {
          final errors = RecipeEditorValidation.validateSnapshot(
            validSnapshot,
            isCreate: true,
            recipeName: 'Carbonara',
          );
          expect(errors, isEmpty);
        },
      );

      test('fails when create mode has empty recipe name', () {
        final errors = RecipeEditorValidation.validateSnapshot(
          validSnapshot,
          isCreate: true,
          recipeName: '   ',
        );
        expect(errors, contains('Recipe name cannot be empty'));
      });

      test('fails when snapshot has 0 ingredients', () {
        final snapshot = validSnapshot.copyWith(ingredients: const []);
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(errors, contains('At least one ingredient is required'));
      });

      test('fails when snapshot has duplicate ingredient slugs', () {
        final snapshot = validSnapshot.copyWith(
          ingredients: const [
            validIngredient,
            IngredientView(
              slug: 'guanciale',
              name: 'Guanciale',
              quantity: QuantityView(amount: 50, unitCode: 'g'),
            ),
          ],
        );
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(errors.any((e) => e.contains('Duplicate ingredient')), isTrue);
      });

      test('fails when more than one anchor ingredient exists', () {
        final snapshot = validSnapshot.copyWith(
          ingredients: const [
            validIngredient,
            IngredientView(
              slug: 'pecorino',
              name: 'Pecorino',
              quantity: QuantityView(amount: 50, unitCode: 'g'),
              anchor: true,
            ),
          ],
        );
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(errors.any((e) => e.contains('At most one anchor')), isTrue);
      });

      test(
        'fails when anchor ingredient is optional or unmeasured to_taste',
        () {
          final optAnchor = validSnapshot.copyWith(
            ingredients: const [
              IngredientView(
                slug: 'guanciale',
                name: 'Guanciale',
                quantity: QuantityView(amount: 100, unitCode: 'g'),
                anchor: true,
                optional: true,
              ),
            ],
          );
          expect(
            RecipeEditorValidation.validateSnapshot(
              optAnchor,
            ).any((e) => e.contains('Anchor ingredient cannot be optional')),
            isTrue,
          );

          final tasteAnchor = validSnapshot.copyWith(
            ingredients: const [
              IngredientView(
                slug: 'salt',
                name: 'Salt',
                quantity: QuantityView(amount: null, unitCode: 'to_taste'),
                anchor: true,
              ),
            ],
          );
          expect(
            RecipeEditorValidation.validateSnapshot(
              tasteAnchor,
            ).any((e) => e.contains('Anchor ingredient cannot be unmeasured')),
            isTrue,
          );
        },
      );

      test('fails when ingredient amount is zero or negative', () {
        final snapshot = validSnapshot.copyWith(
          ingredients: const [
            IngredientView(
              slug: 'guanciale',
              name: 'Guanciale',
              quantity: QuantityView(amount: 0, unitCode: 'g'),
            ),
          ],
        );
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(
          errors.any((e) => e.contains('Quantity must be greater than zero')),
          isTrue,
        );
      });

      test('fails when snapshot has 0 steps', () {
        final snapshot = validSnapshot.copyWith(steps: const []);
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(errors, contains('At least one step is required'));
      });

      test('fails when step instruction contains pipe character |', () {
        final snapshot = validSnapshot.copyWith(
          steps: const [
            StepView(
              id: 'step-1',
              number: 1,
              instruction: 'Mix well | do not overheat',
            ),
          ],
        );
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(
          errors.any((e) => e.contains("Character '|' is not allowed")),
          isTrue,
        );
      });

      test('fails when servings is outside 1..100', () {
        final snapshot0 = validSnapshot.copyWith(
          metadata: validMetadata.copyWith(servings: 0),
        );
        expect(
          RecipeEditorValidation.validateSnapshot(
            snapshot0,
          ).any((e) => e.contains('Servings must be between 1 and 100')),
          isTrue,
        );

        final snapshot101 = validSnapshot.copyWith(
          metadata: validMetadata.copyWith(servings: 101),
        );
        expect(
          RecipeEditorValidation.validateSnapshot(
            snapshot101,
          ).any((e) => e.contains('Servings must be between 1 and 100')),
          isTrue,
        );
      });

      test('fails when total time is 0', () {
        final snapshot = validSnapshot.copyWith(
          metadata: validMetadata.copyWith(
            prepTimeMinutes: 0,
            cookTimeMinutes: 0,
          ),
        );
        final errors = RecipeEditorValidation.validateSnapshot(snapshot);
        expect(errors.any((e) => e.contains('Total time')), isTrue);
      });
    },
  );
}
