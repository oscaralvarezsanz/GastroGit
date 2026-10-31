import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/domain/formatters/quantity_formatter.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';

void main() {
  group('QuantityFormatter', () {
    late AppLocalizations l10nEn;
    late AppLocalizations l10nEs;

    setUpAll(() async {
      l10nEn = await AppLocalizations.delegate.load(const Locale('en'));
      l10nEs = await AppLocalizations.delegate.load(const Locale('es'));
    });

    test('formats metric units with NBSP and locale decimal separators', () {
      const qG = QuantityView(amount: 320, unitCode: 'g');
      const qKg = QuantityView(amount: 0.150, unitCode: 'kg');
      const qMl = QuantityView(amount: 250, unitCode: 'ml');
      const qL = QuantityView(amount: 1.5, unitCode: 'l');

      expect(
        QuantityFormatter.format(qG, l10nEn, const Locale('en')),
        equals('320\u00A0g'),
      );
      expect(
        QuantityFormatter.format(qG, l10nEs, const Locale('es')),
        equals('320\u00A0g'),
      );

      // Trailing zeros stripped: 0.150 -> 0.15 (en) and 0,15 (es)
      expect(
        QuantityFormatter.format(qKg, l10nEn, const Locale('en')),
        equals('0.15\u00A0kg'),
      );
      expect(
        QuantityFormatter.format(qKg, l10nEs, const Locale('es')),
        equals('0,15\u00A0kg'),
      );

      expect(
        QuantityFormatter.format(qMl, l10nEn, const Locale('en')),
        equals('250\u00A0ml'),
      );
      expect(
        QuantityFormatter.format(qL, l10nEs, const Locale('es')),
        equals('1,5\u00A0l'),
      );
    });

    test('formats non-metric units with plurals in en and es', () {
      const tsp1 = QuantityView(amount: 1, unitCode: 'tsp');
      const tbsp2 = QuantityView(amount: 2, unitCode: 'tbsp');
      const cup1 = QuantityView(amount: 1.0, unitCode: 'cup');
      const cup1_5 = QuantityView(amount: 1.5, unitCode: 'cup');
      const cup2 = QuantityView(amount: 2, unitCode: 'cup');

      expect(
        QuantityFormatter.format(tsp1, l10nEn, const Locale('en')),
        equals('1\u00A0tsp'),
      );
      expect(
        QuantityFormatter.format(tsp1, l10nEs, const Locale('es')),
        equals('1\u00A0cdta'),
      );

      expect(
        QuantityFormatter.format(tbsp2, l10nEn, const Locale('en')),
        equals('2\u00A0tbsp'),
      );
      expect(
        QuantityFormatter.format(tbsp2, l10nEs, const Locale('es')),
        equals('2\u00A0cda'),
      );

      expect(
        QuantityFormatter.format(cup1, l10nEn, const Locale('en')),
        equals('1\u00A0cup'),
      );
      expect(
        QuantityFormatter.format(cup1, l10nEs, const Locale('es')),
        equals('1\u00A0taza'),
      );

      expect(
        QuantityFormatter.format(cup1_5, l10nEn, const Locale('en')),
        equals('1.5\u00A0cups'),
      );
      expect(
        QuantityFormatter.format(cup1_5, l10nEs, const Locale('es')),
        equals('1,5\u00A0tazas'),
      );

      expect(
        QuantityFormatter.format(cup2, l10nEn, const Locale('en')),
        equals('2\u00A0cups'),
      );
      expect(
        QuantityFormatter.format(cup2, l10nEs, const Locale('es')),
        equals('2\u00A0tazas'),
      );
    });

    test('formats count multiplier (unit) as ×3 without space', () {
      const qUnit = QuantityView(amount: 3, unitCode: 'unit');

      expect(
        QuantityFormatter.format(qUnit, l10nEn, const Locale('en')),
        equals('×3'),
      );
      expect(
        QuantityFormatter.format(qUnit, l10nEs, const Locale('es')),
        equals('×3'),
      );
    });

    test('formats piece (pc)', () {
      const pc1 = QuantityView(amount: 1, unitCode: 'pc');
      const pc2 = QuantityView(amount: 2, unitCode: 'pc');

      expect(
        QuantityFormatter.format(pc1, l10nEn, const Locale('en')),
        equals('1\u00A0pc'),
      );
      expect(
        QuantityFormatter.format(pc1, l10nEs, const Locale('es')),
        equals('1\u00A0ud'),
      );
      expect(
        QuantityFormatter.format(pc2, l10nEn, const Locale('en')),
        equals('2\u00A0pcs'),
      );
      expect(
        QuantityFormatter.format(pc2, l10nEs, const Locale('es')),
        equals('2\u00A0uds'),
      );
    });

    test('formats clove, slice, pinch', () {
      const clove1 = QuantityView(amount: 1, unitCode: 'clove');
      const clove2 = QuantityView(amount: 2, unitCode: 'clove');
      const slice1 = QuantityView(amount: 1, unitCode: 'slice');
      const slice2 = QuantityView(amount: 2, unitCode: 'slice');
      const pinch1 = QuantityView(amount: 1, unitCode: 'pinch');
      const pinch2 = QuantityView(amount: 2, unitCode: 'pinch');

      expect(
        QuantityFormatter.format(clove1, l10nEn, const Locale('en')),
        equals('1\u00A0clove'),
      );
      expect(
        QuantityFormatter.format(clove1, l10nEs, const Locale('es')),
        equals('1\u00A0diente'),
      );
      expect(
        QuantityFormatter.format(clove2, l10nEn, const Locale('en')),
        equals('2\u00A0cloves'),
      );
      expect(
        QuantityFormatter.format(clove2, l10nEs, const Locale('es')),
        equals('2\u00A0dientes'),
      );

      expect(
        QuantityFormatter.format(slice1, l10nEn, const Locale('en')),
        equals('1\u00A0slice'),
      );
      expect(
        QuantityFormatter.format(slice1, l10nEs, const Locale('es')),
        equals('1\u00A0loncha'),
      );
      expect(
        QuantityFormatter.format(slice2, l10nEn, const Locale('en')),
        equals('2\u00A0slices'),
      );
      expect(
        QuantityFormatter.format(slice2, l10nEs, const Locale('es')),
        equals('2\u00A0lonchas'),
      );

      expect(
        QuantityFormatter.format(pinch1, l10nEn, const Locale('en')),
        equals('1\u00A0pinch'),
      );
      expect(
        QuantityFormatter.format(pinch1, l10nEs, const Locale('es')),
        equals('1\u00A0pizca'),
      );
      expect(
        QuantityFormatter.format(pinch2, l10nEn, const Locale('en')),
        equals('2\u00A0pinches'),
      );
      expect(
        QuantityFormatter.format(pinch2, l10nEs, const Locale('es')),
        equals('2\u00A0pizcas'),
      );
    });

    test('formats to_taste without amount', () {
      const qTaste = QuantityView(unitCode: 'to_taste');
      const qTasteWithAmount = QuantityView(amount: 1, unitCode: 'to_taste');

      expect(
        QuantityFormatter.format(qTaste, l10nEn, const Locale('en')),
        equals('to taste'),
      );
      expect(
        QuantityFormatter.format(qTaste, l10nEs, const Locale('es')),
        equals('al gusto'),
      );
      expect(
        QuantityFormatter.format(qTasteWithAmount, l10nEn, const Locale('en')),
        equals('to taste'),
      );
    });

    test('formats unknown unit code with amount and logs warning', () {
      const qUnknown = QuantityView(amount: 100, unitCode: 'oz');

      expect(
        QuantityFormatter.format(qUnknown, l10nEn, const Locale('en')),
        equals('100\u00A0oz'),
      );
      expect(
        QuantityFormatter.format(qUnknown, l10nEs, const Locale('es')),
        equals('100\u00A0oz'),
      );
    });
  });
}
