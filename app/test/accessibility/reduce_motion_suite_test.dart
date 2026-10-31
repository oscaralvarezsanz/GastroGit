import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/design_system/tokens/gastro_motion.dart';

import '../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Reduce Motion Suite (ADR-017 §7)', () {
    group('GastroMotion.of', () {
      testWidgets('returns standard motion when disableAnimations is false', (
        tester,
      ) async {
        late GastroMotion motion;
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              motion = GastroMotion.of(context);
              return const SizedBox();
            },
          ),
          disableAnimations: false,
        );

        expect(motion.fast, const Duration(milliseconds: 120));
        expect(motion.base, const Duration(milliseconds: 200));
        expect(motion.slow, const Duration(milliseconds: 320));
      });

      testWidgets('returns zero motion when disableAnimations is true', (
        tester,
      ) async {
        late GastroMotion motion;
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              motion = GastroMotion.of(context);
              return const SizedBox();
            },
          ),
          disableAnimations: true,
        );

        expect(motion.fast, Duration.zero);
        expect(motion.base, Duration.zero);
        expect(motion.slow, Duration.zero);
      });
    });

    group('GgSkeleton', () {
      testWidgets(
        'has running animation loop when disableAnimations is false',
        (tester) async {
          await tester.pumpGastro(
            const GgSkeleton.box(width: 100, height: 20),
            disableAnimations: false,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isTrue);
        },
      );

      testWidgets('stops animation loop when disableAnimations is true', (
        tester,
      ) async {
        await tester.pumpGastro(
          const GgSkeleton.box(width: 100, height: 20),
          disableAnimations: true,
          settle: false,
        );

        expect(tester.hasRunningAnimations, isFalse);
      });
    });

    group('GgLoadingIndicator', () {
      testWidgets(
        'is indeterminate and animates when disableAnimations is false',
        (tester) async {
          await tester.pumpGastro(
            const GgLoadingIndicator(),
            disableAnimations: false,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isTrue);
          final cpi = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(cpi.value, isNull);
        },
      );

      testWidgets(
        'is determinate (0.75) and stops animating when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            const GgLoadingIndicator(),
            disableAnimations: true,
            settle: false,
          );

          expect(tester.hasRunningAnimations, isFalse);
          final cpi = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(cpi.value, 0.75);
        },
      );
    });

    group('Overlays with reduce motion', () {
      testWidgets(
        'showGgDialog shows without running animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showGgDialog<void>(
                    context: context,
                    title: 'Dialog Title',
                    content: const Text('Dialog body message.'),
                    primaryAction: const Text('OK'),
                  );
                });
                return const SizedBox();
              },
            ),
            disableAnimations: true,
            settle: false,
          );

          await tester.pump();

          expect(find.text('Dialog Title'), findsOneWidget);
          expect(find.text('Dialog body message.'), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );

      testWidgets(
        'showGgBottomSheet shows without running animations when disableAnimations is true',
        (tester) async {
          await tester.pumpGastro(
            Builder(
              builder: (context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  showGgBottomSheet<void>(
                    context: context,
                    title: 'Sheet Title',
                    builder: (ctx) => const Text('Sheet body message.'),
                  );
                });
                return const SizedBox();
              },
            ),
            disableAnimations: true,
            settle: false,
          );

          await tester.pump();

          expect(find.text('Sheet Title'), findsOneWidget);
          expect(find.text('Sheet body message.'), findsOneWidget);
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    });
  });
}
