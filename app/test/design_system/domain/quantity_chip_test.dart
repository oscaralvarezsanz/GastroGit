import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/quantity_chip.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('QuantityChip', () {
    testWidgets('renders formatted quantity with min width 56', (tester) async {
      const quantity = QuantityView(amount: 320, unitCode: 'g');

      await tester.pumpGastro(
        const QuantityChip(quantity: quantity),
      );

      expect(find.text('320\u00A0g'), findsOneWidget);

      final renderBox = tester.renderObject(find.byType(QuantityChip)) as RenderBox;
      expect(renderBox.size.width, greaterThanOrEqualTo(56.0));
    });

    testWidgets('to_taste renders in italic font style', (tester) async {
      const quantity = QuantityView(unitCode: 'to_taste');

      await tester.pumpGastro(
        const QuantityChip(quantity: quantity),
      );

      expect(find.text('to taste'), findsOneWidget);

      final text = tester.widget<Text>(find.text('to taste'));
      expect(text.style?.fontStyle, equals(FontStyle.italic));
    });

    testWidgets('supports strong emphasis without throwing', (tester) async {
      const quantity = QuantityView(amount: 150, unitCode: 'g');

      await tester.pumpGastro(
        const QuantityChip(
          quantity: quantity,
          emphasis: QuantityEmphasis.strong,
        ),
      );

      expect(find.text('150\u00A0g'), findsOneWidget);
    });
  });
}
