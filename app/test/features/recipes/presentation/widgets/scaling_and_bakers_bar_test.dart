import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/scaling_and_bakers_bar.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('ScalingAndBakersBar', () {
    testWidgets('renders multiplier chips, servings, and triggers callbacks', (
      tester,
    ) async {
      double? selectedMultiplier;
      int? changedServings;
      bool bakersToggled = false;

      await tester.pumpGastro(
        Scaffold(
          body: ScalingAndBakersBar(
            currentMultiplier: 1.0,
            currentServings: 4,
            baseServings: 4,
            hasMassAnchor: true,
            isBakersPercentageActive: false,
            onMultiplierSelected: (m) => selectedMultiplier = m,
            onServingsChanged: (s) => changedServings = s,
            onResetScaling: () {},
            onToggleBakersPercentage: () => bakersToggled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0.5×'), findsOneWidget);
      expect(find.text('1×'), findsOneWidget);
      expect(find.text('2×'), findsOneWidget);
      expect(find.text('4 servings'), findsOneWidget);
      expect(find.text("Baker's %"), findsOneWidget);

      // Scaled preview badge is not shown at 1.0
      expect(find.textContaining('Scaled preview'), findsNothing);
      expect(find.text('Reset to 1×'), findsNothing);

      // Tap 2x
      await tester.tap(find.text('2×'));
      await tester.pump();
      expect(selectedMultiplier, 2.0);

      // Tap Baker's %
      await tester.tap(find.text("Baker's %"));
      await tester.pump();
      expect(bakersToggled, isTrue);

      // Tap increment servings
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      expect(changedServings, 5);

      // Tap decrement servings
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();
      expect(changedServings, 3);
    });

    testWidgets(
      'shows scaled preview badge and reset button when multiplier is not 1.0',
      (tester) async {
        bool resetTapped = false;

        await tester.pumpGastro(
          Scaffold(
            body: ScalingAndBakersBar(
              currentMultiplier: 2.0,
              currentServings: 8,
              baseServings: 4,
              hasMassAnchor: false,
              isBakersPercentageActive: false,
              onMultiplierSelected: (_) {},
              onServingsChanged: (_) {},
              onResetScaling: () => resetTapped = true,
              onToggleBakersPercentage: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Scaled preview (2×)'), findsOneWidget);
        expect(find.text('Reset to 1×'), findsOneWidget);
        // When hasMassAnchor is false, Baker's % is hidden
        expect(find.text("Baker's %"), findsNothing);

        await tester.tap(find.text('Reset to 1×'));
        await tester.pump();
        expect(resetTapped, isTrue);
      },
    );
  });
}
