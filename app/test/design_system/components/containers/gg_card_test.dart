import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgCard', () {
    testWidgets('fires onTap when tapped and has button semantics', (tester) async {
      var tapped = false;
      await tester.pumpGastro(
        GgCard(
          onTap: () => tapped = true,
          child: const Text('Card Content'),
        ),
      );

      expect(
        tester.getSemantics(find.byType(GgCard)),
        matchesSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          label: 'Card Content',
        ),
      );

      await tester.tap(find.text('Card Content'));
      expect(tapped, isTrue);
    });

    testWidgets('applies 2px primary border when selected', (tester) async {
      await tester.pumpGastro(
        const GgCard(
          selected: true,
          child: Text('Selected Card'),
        ),
      );

      // Verify decoration has 2px primary border
      final decoratedBoxes = tester.widgetList<DecoratedBox>(find.byType(DecoratedBox));
      final cardBox = decoratedBoxes.firstWhere(
        (box) => box.decoration is BoxDecoration && (box.decoration as BoxDecoration).border != null,
      );
      final border = (cardBox.decoration as BoxDecoration).border! as Border;
      expect(border.top.width, 2.0);
    });
  });
}
