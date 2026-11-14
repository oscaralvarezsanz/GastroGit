import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';

void main() {
  group('IngredientSlugGenerator (ADR-007)', () {
    test('normalises display names into canonical slugs', () {
      expect(
        IngredientSlugGenerator.fromName('  Pecorino   Romano  '),
        equals('pecorino-romano'),
      );
      expect(
        IngredientSlugGenerator.fromName('Jalapeño Ibérico (100%)'),
        equals('jalapeno-iberico-100'),
      );
      expect(
        IngredientSlugGenerator.fromName('Soß & Æbleskiver'),
        equals('soss-aebleskiver'),
      );
    });

    test('validates valid and invalid slugs', () {
      expect(IngredientSlugGenerator.isValid('pecorino-romano'), isTrue);
      expect(IngredientSlugGenerator.isValid('soss-aebleskiver'), isTrue);
      expect(IngredientSlugGenerator.isValid('-invalid'), isFalse);
      expect(IngredientSlugGenerator.isValid('invalid-'), isFalse);
      expect(IngredientSlugGenerator.isValid('invalid--slug'), isFalse);
      expect(IngredientSlugGenerator.isValid(''), isFalse);
    });

    test('throws FormatException on empty or non-alphanumeric input', () {
      expect(
        () => IngredientSlugGenerator.fromName('   '),
        throwsFormatException,
      );
      expect(
        () => IngredientSlugGenerator.fromName('!!! ???'),
        throwsFormatException,
      );
    });

    test('throws FormatException if slug exceeds 100 characters', () {
      final longName = 'a' * 101;
      expect(
        () => IngredientSlugGenerator.fromName(longName),
        throwsFormatException,
      );
    });
  });

  group('RecipeSlugGenerator (ADR-010)', () {
    test('normalises recipe titles', () {
      expect(
        RecipeSlugGenerator.fromName('  Carbonara   Clásica '),
        equals('carbonara-clasica'),
      );
      expect(
        RecipeSlugGenerator.fromName('Crème Brûlée & Æbleskiver'),
        equals('creme-brulee-aebleskiver'),
      );
    });

    test('validates recipe slugs', () {
      expect(RecipeSlugGenerator.isValid('carbonara-clasica'), isTrue);
      expect(RecipeSlugGenerator.isValid('invalid/slug'), isFalse);
      expect(RecipeSlugGenerator.isValid(''), isFalse);
    });

    test('formats recipe slugs into display names', () {
      expect(
        RecipeSlugGenerator.toDisplayName('carbonara-clasica'),
        equals('Carbonara clasica'),
      );
      expect(
        RecipeSlugGenerator.toDisplayName('tortilla-de-patatas'),
        equals('Tortilla de patatas'),
      );
      expect(RecipeSlugGenerator.toDisplayName(''), equals(''));
    });
  });

  group('BranchSlugGenerator (ADR-012, ADR-019)', () {
    test(
      'generates valid experiment branch slug from title or preset chip',
      () {
        expect(
          BranchSlugGenerator.fromExperimentTitle('🌶 Spicier & Extra Pepper!'),
          equals('exp/spicier-extra-pepper'),
        );
        expect(
          BranchSlugGenerator.fromExperimentTitle('exp/more-garlic'),
          equals('exp/more-garlic'),
        );
        expect(
          BranchSlugGenerator.fromExperimentTitle('🧀 Extra rich'),
          equals('exp/extra-rich'),
        );
        expect(
          BranchSlugGenerator.fromExperimentTitle(
            'Custom Prefix Test',
            prefix: 'variant',
          ),
          equals('variant/custom-prefix-test'),
        );
      },
    );

    test('validates branch names according to ADR-012 regex', () {
      expect(BranchSlugGenerator.isValid('main'), isTrue);
      expect(BranchSlugGenerator.isValid('exp/spicier-extra-pepper'), isTrue);
      expect(BranchSlugGenerator.isValid('feature/v2/new-sauce'), isTrue);

      // Rejects "head"
      expect(BranchSlugGenerator.isValid('head'), isFalse);
      expect(BranchSlugGenerator.isValid('HEAD'), isFalse);

      // Rejects double slashes, trailing slashes, or invalid characters
      expect(BranchSlugGenerator.isValid('exp//pepper'), isFalse);
      expect(BranchSlugGenerator.isValid('/main'), isFalse);
      expect(BranchSlugGenerator.isValid('main/'), isFalse);
      expect(BranchSlugGenerator.isValid(''), isFalse);
    });

    test('caps branch slug to 50 characters', () {
      final longTitle =
          'very-long-experiment-title-that-definitely-exceeds-the-maximum-allowed-length';
      final branch = BranchSlugGenerator.fromExperimentTitle(longTitle);
      expect(branch.length, lessThanOrEqualTo(50));
      expect(BranchSlugGenerator.isValid(branch), isTrue);
    });
  });
}
