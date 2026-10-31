import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgSnackbar', () {
    testWidgets('shows floating snackbar with message and tone icon', (
      tester,
    ) async {
      await tester.pumpGastro(
        Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showGgSnackbar(
                    context,
                    message: 'Recipe saved successfully',
                    tone: GgTone.success,
                  );
                },
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pump(); // Start snackbar animation
      await tester.pump(const Duration(milliseconds: 300)); // Animate in

      expect(find.text('Recipe saved successfully'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });
  });

  group('GgBanner', () {
    testWidgets(
      'renders warning tone with Saffron container and liveRegion semantics',
      (tester) async {
        await tester.pumpGastro(
          const GgBanner(message: 'Offline mode active', tone: GgTone.warning),
        );

        expect(find.text('Offline mode active'), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

        final semantics = tester.getSemantics(find.byType(GgBanner));
        expect(semantics.label, contains('Offline mode active'));
        expect(semantics.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
      },
    );

    testWidgets('fires onDismiss when close button is tapped', (tester) async {
      var dismissed = false;
      await tester.pumpGastro(
        GgBanner(
          message: 'Warning notice',
          tone: GgTone.warning,
          onDismiss: () => dismissed = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(dismissed, isTrue);
    });
  });
}
