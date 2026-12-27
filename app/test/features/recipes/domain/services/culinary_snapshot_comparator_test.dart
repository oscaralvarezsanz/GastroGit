import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';

void main() {
  group('CulinarySnapshotComparator (ADR-019 §2)', () {
    const meta = CookingMetadataView(
      servings: 4,
      prepTimeMinutes: 10,
      cookTimeMinutes: 15,
      difficulty: 'medium',
    );

    test('detects quantity increase, ingredient removal, and addition', () {
      const base = RecipeSnapshotView(
        metadata: meta,
        ingredients: [
          IngredientView(
            slug: 'guanciale',
            name: 'Guanciale',
            quantity: QuantityView(amount: 100, unitCode: 'g'),
          ),
          IngredientView(
            slug: 'whole-egg',
            name: 'Whole egg',
            quantity: QuantityView(amount: 1, unitCode: 'unit'),
          ),
          IngredientView(
            slug: 'egg-yolk',
            name: 'Egg yolk',
            quantity: QuantityView(amount: 3, unitCode: 'unit'),
          ),
        ],
        steps: [],
      );

      const target = RecipeSnapshotView(
        metadata: meta,
        ingredients: [
          IngredientView(
            slug: 'guanciale',
            name: 'Guanciale',
            quantity: QuantityView(amount: 150, unitCode: 'g'),
          ),
          IngredientView(
            slug: 'egg-yolk',
            name: 'Egg yolk',
            quantity: QuantityView(amount: 4, unitCode: 'unit'),
          ),
        ],
        steps: [],
      );

      final diff = CulinarySnapshotComparator.compare(base, target);

      expect(diff.hasChanges, isTrue);

      final guancialeShift = diff.ingredientShifts.firstWhere(
        (s) => s.before?.slug == 'guanciale',
      );
      expect(guancialeShift.kind, equals(IngredientShiftKind.increased));
      expect(guancialeShift.deltaPercent, equals(50.0));
      expect(guancialeShift.symbol, equals('+'));

      final yolkShift = diff.ingredientShifts.firstWhere(
        (s) => s.before?.slug == 'egg-yolk',
      );
      expect(yolkShift.kind, equals(IngredientShiftKind.increased));
      expect(yolkShift.deltaPercent, closeTo(33.33, 0.1));

      final wholeEggShift = diff.ingredientShifts.firstWhere(
        (s) => s.before?.slug == 'whole-egg',
      );
      expect(wholeEggShift.kind, equals(IngredientShiftKind.removed));
      expect(wholeEggShift.symbol, equals('−'));
    });

    test(
      'detects blend/swap when an ingredient is reduced and new one added in same dimension',
      () {
        const base = RecipeSnapshotView(
          metadata: meta,
          ingredients: [
            IngredientView(
              slug: 'pecorino-romano',
              name: 'Pecorino Romano',
              quantity: QuantityView(amount: 50, unitCode: 'g'),
            ),
          ],
          steps: [],
        );

        const target = RecipeSnapshotView(
          metadata: meta,
          ingredients: [
            IngredientView(
              slug: 'pecorino-romano',
              name: 'Pecorino Romano',
              quantity: QuantityView(amount: 30, unitCode: 'g'),
            ),
            IngredientView(
              slug: 'grana-padano',
              name: 'Grana Padano',
              quantity: QuantityView(amount: 20, unitCode: 'g'),
            ),
          ],
          steps: [],
        );

        final diff = CulinarySnapshotComparator.compare(base, target);

        expect(diff.ingredientShifts.length, equals(1));
        final shift = diff.ingredientShifts.first;
        expect(shift.kind, equals(IngredientShiftKind.blended));
        expect(shift.symbol, equals('⇄'));
        expect(shift.reducedFrom?.slug, equals('pecorino-romano'));
        expect(shift.reducedTo?.quantity.amount, equals(30));
        expect(shift.added?.slug, equals('grana-padano'));
      },
    );

    test(
      'detects temperature, timing, order, and instruction deltas on matched step',
      () {
        const step1 = StepView(
          id: 'step-crisp',
          number: 1,
          instruction: 'Crisp guanciale at high heat',
          durationSeconds: 60,
          temperature: TemperatureView(
            degrees: 180,
            unit: TemperatureUnitView.c,
          ),
        );

        const base = RecipeSnapshotView(
          metadata: meta,
          ingredients: [],
          steps: [step1],
        );

        const modifiedStep1 = StepView(
          id: 'step-crisp',
          number: 2,
          instruction: 'Crisp guanciale slowly at low heat',
          durationSeconds: 180,
          temperature: TemperatureView(
            degrees: 160,
            unit: TemperatureUnitView.c,
          ),
        );

        const target = RecipeSnapshotView(
          metadata: meta,
          ingredients: [],
          steps: [modifiedStep1],
        );

        final diff = CulinarySnapshotComparator.compare(base, target);

        expect(diff.techniqueDeltas.length, equals(1));
        final delta = diff.techniqueDeltas.first;
        expect(delta.stepId, equals('step-crisp'));
        expect(delta.badges.length, equals(4));

        final tempDelta = delta.badges.whereType<TempDelta>().first;
        expect(tempDelta.from?.degrees, equals(180));
        expect(tempDelta.to?.degrees, equals(160));
        expect(tempDelta.symbol, equals('🌡'));

        final timingDelta = delta.badges.whereType<TimingDelta>().first;
        expect(timingDelta.fromSeconds, equals(60));
        expect(timingDelta.toSeconds, equals(180));
        expect(timingDelta.symbol, equals('⏱'));

        final orderDelta = delta.badges.whereType<OrderDelta>().first;
        expect(orderDelta.fromNumber, equals(1));
        expect(orderDelta.toNumber, equals(2));
        expect(orderDelta.symbol, equals('↕'));

        final instructionDelta = delta.badges
            .whereType<InstructionDelta>()
            .first;
        expect(instructionDelta.symbol, equals('✎'));
      },
    );

    test(
      'returns hasChanges == false when snapshots have identical content or cosmetic reordering',
      () {
        const ing1 = IngredientView(
          slug: 'spaghetti',
          name: 'Spaghetti',
          quantity: QuantityView(amount: 320, unitCode: 'g'),
        );
        const ing2 = IngredientView(
          slug: 'guanciale',
          name: 'Guanciale',
          quantity: QuantityView(amount: 150, unitCode: 'g'),
        );

        const base = RecipeSnapshotView(
          metadata: meta,
          ingredients: [ing1, ing2],
          steps: [StepView(id: 's1', number: 1, instruction: 'Step 1')],
        );

        // Cosmetic ingredient reordering
        const target = RecipeSnapshotView(
          metadata: meta,
          ingredients: [ing2, ing1],
          steps: [StepView(id: 's1', number: 1, instruction: 'Step 1')],
        );

        final diff = CulinarySnapshotComparator.compare(base, target);
        expect(diff.hasChanges, isFalse);
      },
    );

    test(
      'detects cover-photo-only change and altText change while ignoring signed URL rotation',
      () {
        final base = RecipeSnapshotView(
          metadata: meta,
          ingredients: const [],
          steps: const [StepView(id: 's1', number: 1, instruction: 'Step 1')],
          coverPhoto: MediaRefView(
            mediaId: 'med-1',
            altText: 'Plated pasta',
            url: 'https://cdn.example.com/1?sig=a',
            expiresAt: DateTime.utc(2026, 11, 1, 1),
          ),
        );

        final rotatedUrl = base.copyWith(
          coverPhoto: MediaRefView(
            mediaId: 'med-1',
            altText: 'Plated pasta',
            url: 'https://cdn.example.com/1?sig=b',
            expiresAt: DateTime.utc(2026, 11, 1, 2),
          ),
        );
        final rotatedDiff = CulinarySnapshotComparator.compare(
          base,
          rotatedUrl,
        );
        expect(rotatedDiff.coverPhotoChanged, isFalse);
        expect(rotatedDiff.hasChanges, isFalse);

        final changedAlt = base.copyWith(
          coverPhoto: const MediaRefView(
            mediaId: 'med-1',
            altText: 'Freshly grated pecorino on pasta',
          ),
        );
        final altDiff = CulinarySnapshotComparator.compare(base, changedAlt);
        expect(altDiff.coverPhotoChanged, isTrue);
        expect(altDiff.hasChanges, isTrue);

        final replacedCover = base.copyWith(
          coverPhoto: const MediaRefView(
            mediaId: 'med-2',
            altText: 'Plated pasta',
          ),
        );
        final replacedDiff = CulinarySnapshotComparator.compare(
          base,
          replacedCover,
        );
        expect(replacedDiff.coverPhotoChanged, isTrue);
        expect(replacedDiff.hasChanges, isTrue);

        final removedCover = base.copyWith(coverPhoto: null);
        final removedDiff = CulinarySnapshotComparator.compare(
          base,
          removedCover,
        );
        expect(removedDiff.coverPhotoChanged, isTrue);
        expect(removedDiff.hasChanges, isTrue);
      },
    );

    test(
      'emits PhotoDelta badge on step photo changes while ignoring signed URL rotation',
      () {
        final photo1 = MediaRefView(
          mediaId: 'step-med-1',
          altText: 'Before',
          url: 'https://cdn.example.com/s1?sig=a',
          expiresAt: DateTime.utc(2026, 11, 1, 1),
        );
        final photo1Rotated = MediaRefView(
          mediaId: 'step-med-1',
          altText: 'Before',
          url: 'https://cdn.example.com/s1?sig=b',
          expiresAt: DateTime.utc(2026, 11, 1, 2),
        );
        const photo2 = MediaRefView(mediaId: 'step-med-2', altText: 'After');

        final base = RecipeSnapshotView(
          metadata: meta,
          ingredients: const [],
          steps: [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: photo1,
            ),
          ],
        );

        final rotatedTarget = base.copyWith(
          steps: [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: photo1Rotated,
            ),
          ],
        );
        final rotatedDiff = CulinarySnapshotComparator.compare(
          base,
          rotatedTarget,
        );
        expect(rotatedDiff.techniqueDeltas, isEmpty);
        expect(rotatedDiff.hasChanges, isFalse);

        final replacedTarget = base.copyWith(
          steps: const [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: photo2,
            ),
          ],
        );
        final replacedDiff = CulinarySnapshotComparator.compare(
          base,
          replacedTarget,
        );
        expect(replacedDiff.hasChanges, isTrue);
        expect(replacedDiff.techniqueDeltas, hasLength(1));
        final badge = replacedDiff.techniqueDeltas.first.badges.single;
        expect(badge, isA<PhotoDelta>());
        final photoDelta = badge as PhotoDelta;
        expect(photoDelta.kind, equals(TechniqueDeltaKind.photoChanged));
        expect(photoDelta.symbol, equals('📷'));
        expect(photoDelta.from, equals(photo1));
        expect(photoDelta.to, equals(photo2));

        final altTarget = base.copyWith(
          steps: const [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: MediaRefView(mediaId: 'step-med-1', altText: 'Updated'),
            ),
          ],
        );
        final altDiff = CulinarySnapshotComparator.compare(base, altTarget);
        expect(altDiff.hasChanges, isTrue);
        expect(altDiff.techniqueDeltas.single.badges.single, isA<PhotoDelta>());
      },
    );

    test(
      'ignores whitespace-only altText differences on cover and step photos',
      () {
        const base = RecipeSnapshotView(
          metadata: meta,
          ingredients: [],
          coverPhoto: MediaRefView(mediaId: 'cover-1', altText: null),
          steps: [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: MediaRefView(
                mediaId: 'step-1',
                altText: 'Creamy emulsion',
              ),
            ),
          ],
        );

        const target = RecipeSnapshotView(
          metadata: meta,
          ingredients: [],
          coverPhoto: MediaRefView(mediaId: 'cover-1', altText: '   '),
          steps: [
            StepView(
              id: 's1',
              number: 1,
              instruction: 'Mix well',
              photo: MediaRefView(
                mediaId: 'step-1',
                altText: '  Creamy emulsion  ',
              ),
            ),
          ],
        );

        final diff = CulinarySnapshotComparator.compare(base, target);
        expect(diff.coverPhotoChanged, isFalse);
        expect(diff.techniqueDeltas, isEmpty);
        expect(diff.hasChanges, isFalse);
      },
    );
  });
}
