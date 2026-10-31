import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/layout/two_pane_layout.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'TwoPaneLayout',
  type: TwoPaneLayout,
  path: '[Layout]',
)
Widget twoPaneLayoutUseCase(BuildContext context) {
  final hasSecondary = context.knobs.boolean(
    label: 'Show Detail Pane',
    initialValue: true,
  );

  return TwoPaneLayout(
    primary: Container(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) => ListTile(
          leading: const Icon(Icons.receipt_long),
          title: Text('Recipe #$index'),
          subtitle: const Text('Updated 2 hours ago'),
        ),
      ),
    ),
    secondary: hasSecondary
        ? Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recipe Details',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  'TwoPaneLayout splits into a 380px primary pane and flexible detail pane on expanded screens.',
                ),
              ],
            ),
          )
        : null,
    emptySecondary: const Center(
      child: Text('Select a recipe to view details'),
    ),
  );
}
