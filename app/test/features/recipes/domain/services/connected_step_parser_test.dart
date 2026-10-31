import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/services/connected_step_parser.dart';

void main() {
  group('ConnectedStepParser (ADR-019 §4)', () {
    const guanciale = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
    );
    const pecorino = IngredientView(
      slug: 'pecorino-romano',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 50, unitCode: 'g'),
    );

    test('parses mixed instruction into ordered StepToken stream', () {
      const instruction = 'Crisp @guanciale at 160°C for [8 min]';

      final tokens = ConnectedStepParser.parseInstruction(
        instruction,
        ingredients: [guanciale, pecorino],
      );

      expect(tokens.length, equals(6));
      expect(tokens[0], equals(const TextToken('Crisp ')));
      expect(
        tokens[1],
        equals(
          const IngredientMentionToken(
            rawToken: '@guanciale',
            slug: 'guanciale',
            resolvedIngredient: guanciale,
          ),
        ),
      );
      expect(tokens[2], equals(const TextToken(' at ')));
      expect(
        tokens[3],
        equals(
          const TemperatureToken(
            rawToken: '160°C',
            temperature: TemperatureView(
              degrees: 160,
              unit: TemperatureUnitView.c,
            ),
          ),
        ),
      );
      expect(tokens[4], equals(const TextToken(' for ')));
      expect(
        tokens[5],
        equals(const TimerToken(rawToken: '[8 min]', durationSeconds: 480)),
      );
    });

    test('extractMentionedSlugs extracts all mentioned slugs across steps', () {
      const steps = [
        StepView(
          id: 'step-1',
          number: 1,
          instruction: 'Slice @guanciale into batons.',
        ),
        StepView(
          id: 'step-2',
          number: 2,
          instruction: 'Boil pasta in salted water for [10 min].',
        ),
      ];

      final slugs = ConnectedStepParser.extractMentionedSlugs(steps);
      expect(slugs, contains('guanciale'));
      expect(slugs, isNot(contains('pecorino-romano')));
    });

    test(
      'findUnusedIngredients returns ingredients not mentioned in steps',
      () {
        const steps = [
          StepView(
            id: 'step-1',
            number: 1,
            instruction: 'Crisp @guanciale in a wide pan.',
          ),
        ];

        final unused = ConnectedStepParser.findUnusedIngredients([
          guanciale,
          pecorino,
        ], steps);

        expect(unused.length, equals(1));
        expect(unused.first.slug, equals('pecorino-romano'));
      },
    );

    test(
      'findUnusedIngredients uses name fallback for legacy untagged steps',
      () {
        const steps = [
          StepView(
            id: 'step-1',
            number: 1,
            instruction: 'Grate the Pecorino Romano into a bowl.',
          ),
        ];

        final unused = ConnectedStepParser.findUnusedIngredients([
          pecorino,
        ], steps);

        expect(unused, isEmpty);
      },
    );

    test('inferDurationSeconds extracts first timer token in seconds', () {
      expect(
        ConnectedStepParser.inferDurationSeconds(
          'Simmer gently for [45 min] then rest [5 min]',
        ),
        equals(2700),
      );
      expect(
        ConnectedStepParser.inferDurationSeconds('Stir continuously'),
        isNull,
      );
    });

    test('inferTemperature extracts first temperature token', () {
      expect(
        ConnectedStepParser.inferTemperature('Preheat oven to 180°C'),
        equals(
          const TemperatureView(degrees: 180, unit: TemperatureUnitView.c),
        ),
      );
      expect(
        ConnectedStepParser.inferTemperature('Chill in freezer at -18°C'),
        equals(
          const TemperatureView(degrees: -18, unit: TemperatureUnitView.c),
        ),
      );
      expect(
        ConnectedStepParser.inferTemperature('Cook over medium heat'),
        isNull,
      );
    });
  });
}
