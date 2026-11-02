import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_segmented_control.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  testWidgets('renders options and static label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSegmentedControl<String>(
            label: 'Difficulty',
            selectedValue: 'easy',
            options: const [
              GgSegmentedOption(value: 'easy', label: 'Easy'),
              GgSegmentedOption(value: 'hard', label: 'Hard'),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
  });

  testWidgets('tapping option calls onChanged with new value', (tester) async {
    String? selected = 'easy';
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => GgSegmentedControl<String>(
              selectedValue: selected!,
              options: const [
                GgSegmentedOption(value: 'easy', label: 'Easy'),
                GgSegmentedOption(value: 'hard', label: 'Hard'),
              ],
              onChanged: (val) => setState(() => selected = val),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();
    expect(selected, 'hard');
  });

  testWidgets('disabled control does not trigger onChanged', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSegmentedControl<String>(
            enabled: false,
            selectedValue: 'easy',
            options: const [
              GgSegmentedOption(value: 'easy', label: 'Easy'),
              GgSegmentedOption(value: 'hard', label: 'Hard'),
            ],
            onChanged: (_) => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();
    expect(tapped, isFalse);
  });

  testWidgets('renders errorText with error icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSegmentedControl<String>(
            label: 'Difficulty',
            errorText: 'Selection is required',
            selectedValue: 'easy',
            options: const [
              GgSegmentedOption(value: 'easy', label: 'Easy'),
              GgSegmentedOption(value: 'hard', label: 'Hard'),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Selection is required'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });
}
