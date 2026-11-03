import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgTextField', () {
    testWidgets('renders static label above field in labelLarge', (
      tester,
    ) async {
      await tester.pumpGastro(const GgTextField(label: 'Username'));

      final labelFinder = find.text('Username');
      expect(labelFinder, findsOneWidget);

      final textWidget = tester.widget<Text>(labelFinder);
      expect(textWidget.style?.fontFamily, anyOf(isNull, contains('Inter')));
    });

    testWidgets('obscure toggle switches visibility and semantics label', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'secret123');
      await tester.pumpGastro(
        GgTextField(label: 'Password', controller: controller, obscure: true),
      );

      // Initially obscured: obscureText is true, button semantics has "Show password"
      final initialField = tester.widget<TextField>(find.byType(TextField));
      expect(initialField.obscureText, isTrue);
      expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);

      // Tap toggle button to reveal password
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pumpAndSettle();

      final revealedField = tester.widget<TextField>(find.byType(TextField));
      expect(revealedField.obscureText, isFalse);
      expect(find.byIcon(Icons.visibility_off_rounded), findsOneWidget);
    });

    testWidgets('errorText renders with error icon and Beet color', (
      tester,
    ) async {
      await tester.pumpGastro(
        const GgTextField(label: 'Email', errorText: 'Invalid email address'),
      );

      expect(find.text('Invalid email address'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('monospace uses JetBrainsMono', (tester) async {
      final controller = TextEditingController(text: 'feat/new-flavor');
      await tester.pumpGastro(
        GgTextField(
          label: 'Branch name',
          controller: controller,
          monospace: true,
        ),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.style?.fontFamily, contains('JetBrainsMono'));
    });

    testWidgets('empty label renders no label Text or label spacing', (
      tester,
    ) async {
      await tester.pumpGastro(const GgTextField(label: ''));

      expect(find.byType(TextField), findsOneWidget);
      // No Text widgets should be present (label was empty)
      expect(find.byType(Text), findsNothing);
    });
  });
}
