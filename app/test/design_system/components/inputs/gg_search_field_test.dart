import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_search_field.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgSearchField', () {
    testWidgets('debounces onChanged by 300ms', (tester) async {
      final receivedValues = <String>[];
      final controller = TextEditingController();

      await tester.pumpGastro(
        GgSearchField(
          controller: controller,
          hint: 'Search recipes...',
          onChanged: (val) => receivedValues.add(val),
        ),
      );

      // Enter text rapidly
      await tester.enterText(find.byType(TextField), 's');
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(find.byType(TextField), 'so');
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(find.byType(TextField), 'soup');
      await tester.pump(const Duration(milliseconds: 100));

      // 300ms total passed since first keystroke, but only 100ms since 'soup'
      expect(receivedValues, isEmpty);

      // Fast forward remaining 200ms
      await tester.pump(const Duration(milliseconds: 250));

      // Should only receive the final value once
      expect(receivedValues, ['soup']);
    });

    testWidgets('clear button resets text and calls onClear', (tester) async {
      var cleared = false;
      final controller = TextEditingController(text: 'pasta');

      await tester.pumpGastro(
        GgSearchField(
          controller: controller,
          hint: 'Search...',
          onClear: () => cleared = true,
        ),
      );

      expect(find.byIcon(Icons.clear_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pumpAndSettle();

      expect(controller.text, isEmpty);
      expect(cleared, isTrue);
      expect(find.byIcon(Icons.clear_rounded), findsNothing);
    });
  });
}
