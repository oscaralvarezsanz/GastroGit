import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgIconButton', () {
    testWidgets('fires onPressed on tap and exposes semanticLabel', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpGastro(
        GgIconButton(
          icon: const Icon(Icons.add),
          semanticLabel: 'Add item',
          onPressed: () => tapped = true,
        ),
      );

      expect(
        tester.getSemantics(find.byType(GgIconButton)),
        matchesSemantics(
          label: 'Add item',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.byType(GgIconButton));
      expect(tapped, isTrue);
    });

    testWidgets('enforces >= 48x48 hit target', (tester) async {
      await tester.pumpGastro(
        GgIconButton(
          icon: const Icon(Icons.close),
          semanticLabel: 'Close',
          onPressed: () {},
        ),
      );

      final size = tester.getSize(find.byType(GgIconButton));
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('renders all variants without errors', (tester) async {
      await tester.pumpGastro(
        Column(
          children: [
            GgIconButton(
              icon: const Icon(Icons.star),
              semanticLabel: 'Standard',
              variant: GgIconButtonVariant.standard,
              onPressed: () {},
            ),
            GgIconButton(
              icon: const Icon(Icons.star),
              semanticLabel: 'Filled',
              variant: GgIconButtonVariant.filled,
              onPressed: () {},
            ),
            GgIconButton(
              icon: const Icon(Icons.star),
              semanticLabel: 'Tonal',
              variant: GgIconButtonVariant.tonal,
              onPressed: () {},
            ),
            GgIconButton(
              icon: const Icon(Icons.star),
              semanticLabel: 'Outlined',
              variant: GgIconButtonVariant.outlined,
              onPressed: () {},
            ),
          ],
        ),
      );

      expect(find.byType(GgIconButton), findsNWidgets(4));
    });
  });
}
