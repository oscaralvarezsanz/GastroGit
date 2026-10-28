import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';

void main() {
  group('WindowSize', () {
    test('fromWidth maps boundaries correctly', () {
      expect(WindowSize.fromWidth(0), WindowSize.compact);
      expect(WindowSize.fromWidth(599), WindowSize.compact);
      expect(WindowSize.fromWidth(599.9), WindowSize.compact);
      expect(WindowSize.fromWidth(600), WindowSize.medium);
      expect(WindowSize.fromWidth(800), WindowSize.medium);
      expect(WindowSize.fromWidth(1023), WindowSize.medium);
      expect(WindowSize.fromWidth(1023.9), WindowSize.medium);
      expect(WindowSize.fromWidth(1024), WindowSize.expanded);
      expect(WindowSize.fromWidth(1920), WindowSize.expanded);
    });

    testWidgets('of(context) resolves WindowSize from MediaQuery', (
      tester,
    ) async {
      late WindowSize resolved;

      Widget buildHarness(double width) {
        return MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: Builder(
            builder: (context) {
              resolved = WindowSize.of(context);
              return const SizedBox();
            },
          ),
        );
      }

      await tester.pumpWidget(buildHarness(500));
      expect(resolved, WindowSize.compact);

      await tester.pumpWidget(buildHarness(720));
      expect(resolved, WindowSize.medium);

      await tester.pumpWidget(buildHarness(1280));
      expect(resolved, WindowSize.expanded);
    });

    test('GastroBreakpoints max content width is 1200', () {
      expect(GastroBreakpoints.maxContentWidth, 1200.0);
    });
  });
}
