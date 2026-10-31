import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgTone', () {
    test('contains all required tones', () {
      expect(
        GgTone.values,
        containsAll([
          GgTone.neutral,
          GgTone.info,
          GgTone.success,
          GgTone.warning,
          GgTone.error,
        ]),
      );
    });

    testWidgets('provides correct colors and icons per tone', (tester) async {
      late BuildContext ctx;
      await tester.pumpGastro(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      );

      final theme = Theme.of(ctx);
      final cs = theme.colorScheme;

      // neutral
      expect(GgTone.neutral.icon, isNotNull);
      expect(GgTone.neutral.containerColor(ctx), cs.surfaceContainerHighest);

      // info
      expect(GgTone.info.icon, isNotNull);
      expect(GgTone.info.containerColor(ctx), cs.primaryContainer);

      // success
      expect(GgTone.success.icon, isNotNull);
      expect(GgTone.success.containerColor(ctx), cs.secondaryContainer);

      // warning
      expect(GgTone.warning.icon, isNotNull);
      expect(GgTone.warning.containerColor(ctx), cs.tertiaryContainer);

      // error
      expect(GgTone.error.icon, isNotNull);
      expect(GgTone.error.containerColor(ctx), cs.errorContainer);
    });
  });

  group('GgIllustration', () {
    test('all enum values map to valid BrandAssets SVG paths', () {
      final expectedPaths = {
        GgIllustrationType.welcome: BrandAssets.illustrationWelcome,
        GgIllustrationType.emptyRecipes: BrandAssets.illustrationEmptyRecipes,
        GgIllustrationType.emptySearch: BrandAssets.illustrationEmptySearch,
        GgIllustrationType.offline: BrandAssets.illustrationOffline,
        GgIllustrationType.error: BrandAssets.illustrationError,
        GgIllustrationType.notFound: BrandAssets.illustrationNotFound,
      };

      for (final type in GgIllustrationType.values) {
        expect(type.assetPath, expectedPaths[type]);
      }
    });

    testWidgets('renders SvgPicture with specified width and height', (
      tester,
    ) async {
      await tester.pumpGastro(
        const GgIllustration(
          type: GgIllustrationType.emptySearch,
          width: 160,
          height: 120,
        ),
      );

      final svgFinder = find.byType(SvgPicture);
      expect(svgFinder, findsOneWidget);

      final svgWidget = tester.widget<SvgPicture>(svgFinder);
      expect(svgWidget.width, 160);
      expect(svgWidget.height, 120);
    });
  });
}
