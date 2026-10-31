import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/layout/two_pane_layout.dart';

void main() {
  Widget buildTestable({required Size size, required Widget child}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('TwoPaneLayout', () {
    testWidgets('renders primary on compact when secondary is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          size: const Size(400, 800),
          child: const TwoPaneLayout(primary: Text('Primary Pane')),
        ),
      );

      expect(find.text('Primary Pane'), findsOneWidget);
    });

    testWidgets('renders secondary on compact when secondary is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          size: const Size(400, 800),
          child: const TwoPaneLayout(
            primary: Text('Primary Pane'),
            secondary: Text('Secondary Pane'),
          ),
        ),
      );

      expect(find.text('Primary Pane'), findsNothing);
      expect(find.text('Secondary Pane'), findsOneWidget);
    });

    testWidgets('renders secondary on medium when secondary is provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          size: const Size(800, 1000),
          child: const TwoPaneLayout(
            primary: Text('Primary Pane'),
            secondary: Text('Secondary Pane'),
          ),
        ),
      );

      expect(find.text('Primary Pane'), findsNothing);
      expect(find.text('Secondary Pane'), findsOneWidget);
    });

    testWidgets('renders both primary and secondary side-by-side on expanded', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          size: const Size(1280, 800),
          child: const TwoPaneLayout(
            primary: Text('Primary Pane'),
            secondary: Text('Secondary Pane'),
            primaryWidth: 380,
          ),
        ),
      );

      expect(find.text('Primary Pane'), findsOneWidget);
      expect(find.text('Secondary Pane'), findsOneWidget);
      expect(find.byType(VerticalDivider), findsOneWidget);

      // The parent SizedBox wraps primary with 380 width
      final sizedBox = tester.widget<SizedBox>(
        find
            .ancestor(
              of: find.text('Primary Pane'),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(sizedBox.width, 380);
    });

    testWidgets(
      'renders emptySecondary fallback on expanded when secondary is null',
      (tester) async {
        await tester.pumpWidget(
          buildTestable(
            size: const Size(1280, 800),
            child: const TwoPaneLayout(
              primary: Text('Primary Pane'),
              emptySecondary: Text('No detail selected'),
            ),
          ),
        );

        expect(find.text('Primary Pane'), findsOneWidget);
        expect(find.text('No detail selected'), findsOneWidget);
      },
    );
  });
}
