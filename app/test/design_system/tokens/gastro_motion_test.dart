import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/tokens/gastro_motion.dart';

void main() {
  group('GastroMotion', () {
    test('default standard motion matches ADR-017 values', () {
      const motion = GastroMotion.standard;
      expect(motion.fast, const Duration(milliseconds: 120));
      expect(motion.base, const Duration(milliseconds: 200));
      expect(motion.slow, const Duration(milliseconds: 320));
      expect(motion.enter, Easing.emphasizedDecelerate);
      expect(motion.exit, Curves.easeInCubic);
    });

    testWidgets(
      'of(context) returns standard durations when animations enabled',
      (tester) async {
        late GastroMotion resolved;

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: false),
            child: Builder(
              builder: (context) {
                resolved = GastroMotion.of(context);
                return const SizedBox();
              },
            ),
          ),
        );

        expect(resolved.fast, const Duration(milliseconds: 120));
        expect(resolved.base, const Duration(milliseconds: 200));
        expect(resolved.slow, const Duration(milliseconds: 320));
      },
    );

    testWidgets('of(context) returns zero durations when animations disabled', (
      tester,
    ) async {
      late GastroMotion resolved;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              resolved = GastroMotion.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(resolved.fast, Duration.zero);
      expect(resolved.base, Duration.zero);
      expect(resolved.slow, Duration.zero);
      // Curves are preserved
      expect(resolved.enter, Easing.emphasizedDecelerate);
      expect(resolved.exit, Curves.easeInCubic);
    });
  });
}
