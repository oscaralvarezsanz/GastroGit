import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Chip',
  type: GgChip,
  path: '[Foundations]',
)
Widget chipUseCase(BuildContext context) {
  final label = context.knobs.string(
    label: 'Label',
    initialValue: 'Gluten-Free',
  );

  final isSelected = context.knobs.boolean(
    label: 'Selected',
    initialValue: false,
  );

  final tone = context.knobs.list(
    label: 'Tone',
    options: GgTone.values,
    initialOption: GgTone.neutral,
    labelBuilder: (t) => t.name,
  );

  final showIcon = context.knobs.boolean(
    label: 'Show Icon',
    initialValue: true,
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: GgChip(
        label: label,
        selected: isSelected,
        tone: tone,
        icon: showIcon ? const Icon(Icons.eco_rounded) : null,
        onSelected: (_) {},
      ),
    ),
  );
}
