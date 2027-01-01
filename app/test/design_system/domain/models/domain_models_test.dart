import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';

void main() {
  group('Domain View Models', () {
    test('QuantityView supports null amount and value equality', () {
      const q1 = QuantityView(amount: 320.0, unitCode: 'g');
      const q2 = QuantityView(amount: 320.0, unitCode: 'g');
      const q3 = QuantityView(unitCode: 'to_taste');

      expect(q1, equals(q2));
      expect(q3.amount, isNull);
      expect(q3.unitCode, equals('to_taste'));
      expect(q1.copyWith(amount: 150.0).amount, equals(150.0));
    });

    test('TemperatureView supports celsius and fahrenheit', () {
      const t1 = TemperatureView(degrees: 180, unit: TemperatureUnitView.c);
      const t2 = TemperatureView(degrees: 356, unit: TemperatureUnitView.f);

      expect(t1.degrees, equals(180));
      expect(t1.unit, equals(TemperatureUnitView.c));
      expect(t2.degrees, equals(356));
      expect(t2.unit, equals(TemperatureUnitView.f));
      expect(t1.copyWith(degrees: 200).degrees, equals(200));
    });

    test('IngredientView initializes with defaults and equality', () {
      const ing = IngredientView(
        slug: 'spaghetti',
        name: 'Spaghetti',
        quantity: QuantityView(amount: 320.0, unitCode: 'g'),
      );

      expect(ing.optional, isFalse);
      expect(ing.anchor, isFalse);
      expect(ing.preparation, isNull);

      final modified = ing.copyWith(anchor: true, preparation: 'al dente');
      expect(modified.anchor, isTrue);
      expect(modified.preparation, equals('al dente'));
    });

    test('StepView initializes with defaults and optional meta', () {
      const step = StepView(id: 'step-1', number: 1, instruction: 'Boil pasta');

      expect(step.durationSeconds, isNull);
      expect(step.temperature, isNull);

      final withMeta = step.copyWith(
        durationSeconds: 600,
        temperature: const TemperatureView(
          degrees: 100,
          unit: TemperatureUnitView.c,
        ),
      );
      expect(withMeta.durationSeconds, equals(600));
      expect(withMeta.temperature?.degrees, equals(100));
    });

    test('CommitView initializes with defaults and equality', () {
      final now = DateTime(2026, 10, 30, 12);
      final commit = CommitView(
        hash: 'a1b2c3d4e5f6',
        message: 'Add carbonara recipe',
        createdAt: now,
      );

      expect(commit.isMerge, isFalse);
      expect(commit.authorHandle, isNull);
      expect(commit.authorName, isNull);

      final mergeCommit = commit.copyWith(
        isMerge: true,
        authorHandle: 'oscar',
        authorName: 'Oscar Alvarez',
      );
      expect(mergeCommit.isMerge, isTrue);
      expect(mergeCommit.authorHandle, equals('oscar'));
      expect(mergeCommit.authorName, equals('Oscar Alvarez'));
    });

    test('BranchView initializes with defaults and equality', () {
      const branch = BranchView(name: 'main');

      expect(branch.isDefault, isFalse);
      expect(branch.laneIndex, equals(0));

      final activeBranch = branch.copyWith(isDefault: true, laneIndex: 2);
      expect(activeBranch.isDefault, isTrue);
      expect(activeBranch.laneIndex, equals(2));
    });

    test('MediaRefView initializes with optional metadata and equality', () {
      final expiresAt = DateTime.utc(2026, 12, 27, 12);
      final media1 = MediaRefView(
        mediaId: 'm-1',
        sha256: 'abc123',
        width: 1600,
        height: 900,
        altText: 'Wood-fired pizza',
        url: 'https://cdn.example.com/pizza.webp',
        expiresAt: expiresAt,
      );
      final media2 = MediaRefView(
        mediaId: 'm-1',
        sha256: 'abc123',
        width: 1600,
        height: 900,
        altText: 'Wood-fired pizza',
        url: 'https://cdn.example.com/pizza.webp',
        expiresAt: expiresAt,
      );
      const minimal = MediaRefView(mediaId: 'm-2');

      expect(media1, equals(media2));
      expect(minimal.url, isNull);
      expect(minimal.altText, isNull);
      expect(minimal.copyWith(altText: 'Updated').altText, equals('Updated'));
    });

    test('StepView supports optional photo field', () {
      const photo = MediaRefView(mediaId: 'step-m1', altText: 'Dice onions');
      const step = StepView(
        id: 'step-2',
        number: 2,
        instruction: 'Dice onions finely',
        photo: photo,
      );

      expect(step.photo, equals(photo));
    });
  });
}
