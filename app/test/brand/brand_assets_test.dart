import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/brand_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BrandAssets', () {
    for (final assetPath in BrandAssets.all) {
      test('asset exists in rootBundle: $assetPath', () async {
        final data = await rootBundle.load(assetPath);
        expect(
          data.lengthInBytes,
          greaterThan(0),
          reason: 'Asset $assetPath should not be empty',
        );
      });
    }

    for (final svgPath in BrandAssets.allSvgs) {
      testWidgets('SVG parses and renders with SvgPicture: $svgPath', (
        tester,
      ) async {
        final rawSvg = await rootBundle.loadString(svgPath);
        expect(rawSvg.trim(), startsWith('<svg'));
        expect(rawSvg.trim(), endsWith('</svg>'));

        final loader = SvgAssetLoader(svgPath);
        final bytes = await loader.loadBytes(null);
        expect(bytes.lengthInBytes, greaterThan(0));

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SvgPicture.asset(
                  svgPath,
                  width: 96,
                  height: 96,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SvgPicture), findsOneWidget);
      });
    }
  });
}

