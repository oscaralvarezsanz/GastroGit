import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_select.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  final testItems = [
    const GgSelectItem(value: 'g', label: 'Grams (g)', category: 'Mass'),
    const GgSelectItem(value: 'kg', label: 'Kilograms (kg)', category: 'Mass'),
    const GgSelectItem(
      value: 'ml',
      label: 'Milliliters (ml)',
      category: 'Volume',
    ),
  ];

  testWidgets('renders trigger with selected value and static label', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            label: 'Unit',
            selectedValue: 'g',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Unit'), findsOneWidget);
    expect(find.text('Grams (g)'), findsOneWidget);
  });

  testWidgets('renders hint when selectedValue is null', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            hint: 'Choose a unit',
            selectedValue: null,
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Choose a unit'), findsOneWidget);
  });

  testWidgets(
    'tapping trigger opens popover menu and selecting item updates value',
    (tester) async {
      String? selected = 'g';
      await tester.pumpWidget(
        MaterialApp(
          theme: GastroTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => GgSelect<String>(
                selectedValue: selected,
                items: testItems,
                onChanged: (val) => setState(() => selected = val),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GgSelect<String>));
      await tester.pumpAndSettle();

      expect(find.text('Kilograms (kg)'), findsOneWidget);
      await tester.tap(find.text('Kilograms (kg)'));
      await tester.pumpAndSettle();

      expect(selected, 'kg');
    },
  );

  testWidgets('search filters items by label and category', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            searchable: true,
            selectedValue: 'g',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GgSelect<String>));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Milli');
    await tester.pumpAndSettle();

    expect(find.text('Milliliters (ml)'), findsOneWidget);
    expect(find.text('Kilograms (kg)'), findsNothing);
  });

  testWidgets('renders fallback string when selectedValue is unlisted', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            selectedValue: 'custom_pinch',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('custom_pinch'), findsOneWidget);
  });

  testWidgets('disabled select does not open menu on tap', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            enabled: false,
            selectedValue: 'g',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GgSelect<String>));
    await tester.pumpAndSettle();

    expect(find.text('Kilograms (kg)'), findsNothing);
  });
}
