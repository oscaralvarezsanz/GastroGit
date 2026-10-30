import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Card',
  type: GgCard,
  path: '[Foundations]',
)
Widget cardUseCase(BuildContext context) {
  final isSelected = context.knobs.boolean(
    label: 'Selected',
    initialValue: false,
  );

  final isInteractive = context.knobs.boolean(
    label: 'Interactive (onTap)',
    initialValue: true,
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: GgCard(
          selected: isSelected,
          onTap: isInteractive ? () {} : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Classic Sourdough Loaf',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                'High-hydration artisanal bread with open crumb and blistered crust.',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
