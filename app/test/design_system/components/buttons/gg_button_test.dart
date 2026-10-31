import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgButton', () {
    testWidgets('fires onPressed when tapped', (tester) async {
      var tapped = false;
      await tester.pumpGastro(
        GgButton(label: 'Click me', onPressed: () => tapped = true),
      );

      await tester.tap(find.text('Click me'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets(
      'isLoading blocks taps, shows spinner, and sets Loading semantics',
      (tester) async {
        var tapped = false;
        await tester.pumpGastro(
          GgButton(
            label: 'Submit',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
          settle: false,
        );

        // Label is hidden or replaced by spinner
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Taps should not trigger callback
        await tester.tap(find.byType(GgButton), warnIfMissed: false);
        await tester.pump();
        expect(tapped, isFalse);

        // Semantics should expose Loading
        expect(
          tester.getSemantics(find.byType(GgButton)),
          matchesSemantics(
            label: 'Loading',
            isButton: true,
            isLiveRegion: true,
          ),
        );
      },
    );

    testWidgets('disabled when onPressed is null', (tester) async {
      await tester.pumpGastro(
        const GgButton(label: 'Disabled', onPressed: null),
      );

      final button = tester.widget<ButtonStyleButton>(
        find.byType(FilledButton),
      );
      expect(button.enabled, isFalse);
    });

    testWidgets('sizes enforce heights: m = 48, l = 56', (tester) async {
      await tester.pumpGastro(
        const Column(
          children: [
            GgButton(label: 'Medium', size: GgButtonSize.m),
            GgButton(label: 'Large', size: GgButtonSize.l),
          ],
        ),
      );

      final sizeM = tester.getSize(find.widgetWithText(GgButton, 'Medium'));
      expect(sizeM.height, 48.0);

      final sizeL = tester.getSize(find.widgetWithText(GgButton, 'Large'));
      expect(sizeL.height, 56.0);
    });

    testWidgets('variants use expected color scheme tokens', (tester) async {
      await tester.pumpGastro(
        const Column(
          children: [
            GgButton(label: 'Primary', variant: GgButtonVariant.primary),
            GgButton(label: 'Secondary', variant: GgButtonVariant.secondary),
            GgButton(label: 'Tonal', variant: GgButtonVariant.tonal),
            GgButton(label: 'Ghost', variant: GgButtonVariant.ghost),
            GgButton(
              label: 'Destructive',
              variant: GgButtonVariant.destructive,
            ),
          ],
        ),
      );

      expect(
        find.byType(FilledButton),
        findsNWidgets(3),
      ); // primary, tonal, destructive
      expect(find.byType(OutlinedButton), findsOneWidget); // secondary
      expect(find.byType(TextButton), findsOneWidget); // ghost
    });

    testWidgets('expand makes button occupy available width', (tester) async {
      await tester.pumpGastro(
        const Center(
          child: SizedBox(
            width: 320,
            child: GgButton(label: 'Expanded', expand: true),
          ),
        ),
      );

      final size = tester.getSize(find.widgetWithText(GgButton, 'Expanded'));
      expect(size.width, 320.0);
    });
  });
}
