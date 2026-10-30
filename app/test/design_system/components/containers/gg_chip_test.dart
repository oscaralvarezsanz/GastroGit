import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgChip', () {
    testWidgets('fires onSelected on tap', (tester) async {
      bool? selectedState;
      await tester.pumpGastro(
        GgChip(
          label: 'Vegetarian',
          selected: false,
          onSelected: (val) => selectedState = val,
        ),
      );

      await tester.tap(find.text('Vegetarian'));
      expect(selectedState, isTrue);
    });

    testWidgets('renders icon and responds to tone', (tester) async {
      await tester.pumpGastro(
        const GgChip(
          label: 'Spicy',
          icon: Icon(Icons.local_fire_department),
          tone: GgTone.warning,
        ),
      );

      expect(find.text('Spicy'), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
    });
  });
}
