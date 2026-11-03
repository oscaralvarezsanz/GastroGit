import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';

void main() {
  final testDestinations = [
    const AdaptiveScaffoldDestination(
      label: 'Explore',
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore),
    ),
    const AdaptiveScaffoldDestination(
      label: 'My Recipes',
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
    ),
    const AdaptiveScaffoldDestination(
      label: 'Profile',
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
    ),
  ];

  Widget buildTestScaffold({
    required Size size,
    int currentIndex = 0,
    ValueChanged<int>? onDestinationSelected,
    Brightness brightness = Brightness.light,
  }) {
    return ProviderScope(
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
      ],
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: AdaptiveScaffold(
            currentIndex: currentIndex,
            onDestinationSelected: onDestinationSelected ?? (_) {},
            destinations: testDestinations,
            body: const Center(child: Text('Test Body Content')),
          ),
        ),
      ),
    );
  }

  group('AdaptiveScaffold Responsive Breakpoints', () {
    testWidgets(
      'renders NavigationBar and no NavigationRail on compact (390x844)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestScaffold(size: const Size(390, 844)));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.text('Test Body Content'), findsOneWidget);
      },
    );

    testWidgets(
      'renders collapsed NavigationRail and no NavigationBar on medium (800x1024)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1024));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestScaffold(size: const Size(800, 1024)));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(NavigationRail), findsOneWidget);

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.extended, isFalse);
      },
    );

    testWidgets(
      'renders extended ExtendedNavigationRail with wordmark and symbol on expanded (1280x800)',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestScaffold(size: const Size(1280, 800)));
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(ExtendedNavigationRail), findsOneWidget);

        // Verify wordmark and symbol SVG widgets are present in the extended rail header
        final svgFinders = find.byType(SvgPicture);
        expect(svgFinders, findsWidgets);

        final wordmarkSvg = svgFinders.evaluate().any((element) {
          final svg = element.widget as SvgPicture;
          final bytesLoader = svg.bytesLoader;
          return bytesLoader.toString().contains(BrandAssets.wordmarkLight);
        });
        expect(wordmarkSvg, isTrue);

        final symbolSvg = svgFinders.evaluate().any((element) {
          final svg = element.widget as SvgPicture;
          final bytesLoader = svg.bytesLoader;
          return bytesLoader.toString().contains(BrandAssets.symbol);
        });
        expect(symbolSvg, isTrue);
      },
    );

    testWidgets(
      'renders dark wordmark and symbol on expanded (1280x800) in dark mode',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1280, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          buildTestScaffold(
            size: const Size(1280, 800),
            brightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ExtendedNavigationRail), findsOneWidget);

        final svgFinders = find.byType(SvgPicture);
        expect(svgFinders, findsWidgets);

        final wordmarkDarkSvg = svgFinders.evaluate().any((element) {
          final svg = element.widget as SvgPicture;
          final bytesLoader = svg.bytesLoader;
          return bytesLoader.toString().contains(BrandAssets.wordmarkDark);
        });
        expect(wordmarkDarkSvg, isTrue);

        final symbolDarkSvg = svgFinders.evaluate().any((element) {
          final svg = element.widget as SvgPicture;
          final bytesLoader = svg.bytesLoader;
          return bytesLoader.toString().contains(BrandAssets.symbolDark);
        });
        expect(symbolDarkSvg, isTrue);
      },
    );

    testWidgets('Alt+1, Alt+2, Alt+3 switch tabs via keyboard shortcuts', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final selectedIndexes = <int>[];

      await tester.pumpWidget(
        buildTestScaffold(
          size: const Size(1280, 800),
          currentIndex: 0,
          onDestinationSelected: selectedIndexes.add,
        ),
      );
      await tester.pumpAndSettle();

      // Send Alt+2
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(selectedIndexes, contains(1));

      // Send Alt+3
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit3);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(selectedIndexes, contains(2));

      // Send Alt+1
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();

      expect(selectedIndexes, contains(0));
    });
  });
}
