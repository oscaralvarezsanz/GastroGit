// Renders brand SVG masters to PNG files in `assets/generated/` and produces
// the one-page visual review sheet `assets/brand/preview.png`.
//
// Invoked by `tool/brand/export_icons.ps1` via:
//   flutter test tool/brand/export_rasters_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/brand_assets.dart';

Future<void> _loadBrandFonts() async {
  Future<void> loadFont(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final path in assets) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await loadFont('Fraunces', ['assets/fonts/fraunces/Fraunces-SemiBold.ttf']);
  await loadFont('Inter', [
    'assets/fonts/inter/Inter-Regular.ttf',
    'assets/fonts/inter/Inter-Medium.ttf',
    'assets/fonts/inter/Inter-SemiBold.ttf',
  ]);
  await loadFont('JetBrainsMono', [
    'assets/fonts/jetbrains_mono/JetBrainsMono-Medium.ttf',
  ]);
}

Future<void> _exportWidgetToPng(
  WidgetTester tester, {
  required Widget child,
  required Size size,
  required String outPath,
}) async {
  final key = GlobalKey();
  await tester.binding.setSurfaceSize(size);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  late final ByteData byteData;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    byteData = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    image.dispose();

    final file = File(outPath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
  });
}

Widget _svgFile(
  String path, {
  double? width,
  double? height,
  Color? color,
}) {
  final svgString = File(path).readAsStringSync();
  return SvgPicture.string(
    svgString,
    width: width,
    height: height,
    colorFilter: color != null
        ? ColorFilter.mode(color, BlendMode.srcIn)
        : null,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Exports master PNGs from SVGs and generates preview.png', (
    tester,
  ) async {
    await tester.runAsync(_loadBrandFonts);

    // 1. Export 1024x1024 app_icon.png
    await _exportWidgetToPng(
      tester,
      size: const Size(1024, 1024),
      outPath: 'assets/generated/app_icon.png',
      child: _svgFile(BrandAssets.appIcon, width: 1024, height: 1024),
    );

    // 2. Export 1024x1024 app_icon_foreground.png
    await _exportWidgetToPng(
      tester,
      size: const Size(1024, 1024),
      outPath: 'assets/generated/app_icon_foreground.png',
      child: _svgFile(BrandAssets.appIconForeground, width: 1024, height: 1024),
    );

    // 3. Export 1024x1024 app_icon_background.png
    await _exportWidgetToPng(
      tester,
      size: const Size(1024, 1024),
      outPath: 'assets/generated/app_icon_background.png',
      child: _svgFile(BrandAssets.appIconBackground, width: 1024, height: 1024),
    );

    // 4. Export 1024x1024 app_icon_maskable.png
    await _exportWidgetToPng(
      tester,
      size: const Size(1024, 1024),
      outPath: 'assets/generated/app_icon_maskable.png',
      child: _svgFile(BrandAssets.appIconMaskable, width: 1024, height: 1024),
    );

    // 5. Export 1024x1024 symbol_mono.png (padded inside 66% adaptive monochrome safe zone)
    await _exportWidgetToPng(
      tester,
      size: const Size(1024, 1024),
      outPath: 'assets/generated/symbol_mono.png',
      child: Center(
        child: _svgFile(
          BrandAssets.symbolMono,
          width: 528,
          height: 528,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    );

    // 6. Export 768x768 splash_light.png
    await _exportWidgetToPng(
      tester,
      size: const Size(768, 768),
      outPath: 'assets/generated/splash_light.png',
      child: _svgFile(BrandAssets.splashLight, width: 768, height: 768),
    );

    // 7. Export 768x768 splash_dark.png
    await _exportWidgetToPng(
      tester,
      size: const Size(768, 768),
      outPath: 'assets/generated/splash_dark.png',
      child: _svgFile(BrandAssets.splashDark, width: 768, height: 768),
    );

    // 8. Export 16/32/48 px favicons for legibility verification
    // For 16 px, simplify by dropping the middle node on the center tine (ADR-017 §4.1)
    await _exportWidgetToPng(
      tester,
      size: const Size(48, 48),
      outPath: 'assets/generated/favicon-48.png',
      child: _svgFile(BrandAssets.appIcon, width: 48, height: 48),
    );
    await _exportWidgetToPng(
      tester,
      size: const Size(32, 32),
      outPath: 'assets/generated/favicon-32.png',
      child: _svgFile(BrandAssets.appIcon, width: 32, height: 32),
    );
    final simplified16Svg = File(BrandAssets.appIcon)
        .readAsStringSync()
        .replaceAll('<circle cx="48" cy="36" r="6" fill="#FBF7F0"/>', '');
    await _exportWidgetToPng(
      tester,
      size: const Size(16, 16),
      outPath: 'assets/generated/favicon-16.png',
      child: SvgPicture.string(simplified16Svg, width: 16, height: 16),
    );

    // 9. Export one-page visual review sheet `assets/brand/preview.png` (1600x1320)
    const paper = Color(0xFFFBF7F0);
    const castIron = Color(0xFF17140F);
    const ink = Color(0xFF1F1B16);
    const darkText = Color(0xFFF3EDE3);
    const muted = Color(0xFF5E554A);
    const crust = Color(0xFF8F8576);
    const tomato = Color(0xFFB8321C);

    Widget sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Fraunces',
          fontWeight: FontWeight.w600,
          fontSize: 22,
          color: ink,
        ),
      ),
    );

    Widget caption(String text, {Color color = muted}) => Text(
      text,
      style: TextStyle(
        fontFamily: 'JetBrainsMono',
        fontWeight: FontWeight.w500,
        fontSize: 12,
        color: color,
      ),
    );

    await _exportWidgetToPng(
      tester,
      size: const Size(1600, 1320),
      outPath: 'assets/brand/preview.png',
      child: Container(
        color: paper,
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _svgFile(BrandAssets.symbol, width: 56, height: 56),
                    const SizedBox(width: 20),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GastroGit — Brand Identity & Assets Preview (ADR-017)',
                          style: TextStyle(
                            fontFamily: 'Fraunces',
                            fontWeight: FontWeight.w600,
                            fontSize: 28,
                            color: ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Kitchen meets terminal · Warm editorial · Phase 3 Task 01',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: tomato,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'GATE G4 · TASK 01',
                    style: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Row 1: Symbol + Wordmark Lockups (Light & Dark) + App Icons
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Symbol & Lockups
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle('1. Symbol & Horizontal Wordmark Lockups'),
                      Row(
                        children: [
                          // Light card
                          Expanded(
                            child: Container(
                              height: 140,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: paper,
                                border: Border.all(color: crust),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  caption('LIGHT LOCKUP (Paper #FBF7F0)'),
                                  Row(
                                    children: [
                                      _svgFile(
                                        BrandAssets.symbol,
                                        width: 48,
                                        height: 48,
                                      ),
                                      const SizedBox(width: 24),
                                      _svgFile(
                                        BrandAssets.wordmarkLight,
                                        height: 44,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Dark card
                          Expanded(
                            child: Container(
                              height: 140,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: castIron,
                                border: Border.all(color: crust),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  caption(
                                    'DARK LOCKUP (Cast Iron #17140F)',
                                    color: darkText,
                                  ),
                                  Row(
                                    children: [
                                      _svgFile(
                                        BrandAssets.symbolMono,
                                        width: 48,
                                        height: 48,
                                        color: darkText,
                                      ),
                                      const SizedBox(width: 24),
                                      _svgFile(
                                        BrandAssets.wordmarkDark,
                                        height: 44,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 28),
                // App Icons at multiple scales
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle(
                        '2. App Icon (1024 master, 180 iOS, 48/32/16)',
                      ),
                      Container(
                        height: 140,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: crust),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _svgFile(
                                  BrandAssets.appIcon,
                                  width: 84,
                                  height: 84,
                                ),
                                const SizedBox(height: 6),
                                caption('1024 px'),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _svgFile(
                                  BrandAssets.appIcon,
                                  width: 60,
                                  height: 60,
                                ),
                                const SizedBox(height: 6),
                                caption('180 px'),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _svgFile(
                                  BrandAssets.appIcon,
                                  width: 48,
                                  height: 48,
                                ),
                                const SizedBox(height: 6),
                                caption('48 px'),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _svgFile(
                                  BrandAssets.appIcon,
                                  width: 32,
                                  height: 32,
                                ),
                                const SizedBox(height: 6),
                                caption('32 px'),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _svgFile(
                                  BrandAssets.appIcon,
                                  width: 16,
                                  height: 16,
                                ),
                                const SizedBox(height: 6),
                                caption('16 px'),
                              ],
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: ink,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: _svgFile(
                                    BrandAssets.symbolMono,
                                    width: 38,
                                    height: 38,
                                    color: paper,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                caption('Mono'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Row 2: Custom 24x24 Glyphs + Bundled Typography
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle(
                        '3. Custom 24×24 Glyphs (2 px stroke, round caps/joins)',
                      ),
                      Container(
                        height: 130,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: crust),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (final entry in const [
                              ('commit.svg', BrandAssets.iconCommit),
                              ('branch.svg', BrandAssets.iconBranch),
                              ('fork.svg', BrandAssets.iconFork),
                              ('merge.svg', BrandAssets.iconMerge),
                              ('history.svg', BrandAssets.iconHistory),
                              ('recipe_repo.svg', BrandAssets.iconRecipeRepo),
                            ])
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      _svgFile(
                                        entry.$2,
                                        width: 24,
                                        height: 24,
                                        color: ink,
                                      ),
                                      const SizedBox(width: 8),
                                      _svgFile(
                                        entry.$2,
                                        width: 36,
                                        height: 36,
                                        color: tomato,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  caption(entry.$1),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle('4. Bundled OFL Font Families'),
                      Container(
                        height: 130,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: crust),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Fraunces SemiBold (600) — Carbonara clásica',
                              style: TextStyle(
                                fontFamily: 'Fraunces',
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: ink,
                              ),
                            ),
                            Text(
                              'Inter 400 / 500 / 600 — 320 g spaghetti · 150 g guanciale',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                                color: ink,
                              ),
                            ),
                            Text(
                              'JetBrains Mono 500 — oscar/carbonara-clasica @ a3f8a80 (exp/more-pepper)',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: tomato,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // Row 3: Illustrations (Light Paper & Dark Cast Iron)
            sectionTitle(
              '5. Illustrations (240×180, 2.5 px currentColor line + Saffron/Tomato/Basil accent)',
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        for (final item in const [
                          ('welcome.svg', BrandAssets.illustrationWelcome),
                          (
                            'empty_recipes.svg',
                            BrandAssets.illustrationEmptyRecipes,
                          ),
                          (
                            'empty_search.svg',
                            BrandAssets.illustrationEmptySearch,
                          ),
                          ('offline.svg', BrandAssets.illustrationOffline),
                          ('error.svg', BrandAssets.illustrationError),
                          ('not_found.svg', BrandAssets.illustrationNotFound),
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: paper,
                                border: Border.all(color: crust),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: _svgFile(
                                      item.$2,
                                      width: 200,
                                      height: 150,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  caption('${item.$1} (Light)'),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Row(
                      children: [
                        for (final item in const [
                          ('welcome.svg', BrandAssets.illustrationWelcome),
                          (
                            'empty_recipes.svg',
                            BrandAssets.illustrationEmptyRecipes,
                          ),
                          (
                            'empty_search.svg',
                            BrandAssets.illustrationEmptySearch,
                          ),
                          ('offline.svg', BrandAssets.illustrationOffline),
                          ('error.svg', BrandAssets.illustrationError),
                          ('not_found.svg', BrandAssets.illustrationNotFound),
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: castIron,
                                border: Border.all(color: crust),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: SvgPicture.string(
                                      File(item.$2)
                                          .readAsStringSync()
                                          .replaceAll(
                                            'currentColor',
                                            '#F3EDE3',
                                          ),
                                      width: 200,
                                      height: 150,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  caption('${item.$1} (Dark)', color: darkText),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });
}
