import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Icon Button',
  type: GgIconButton,
  path: '[Foundations]',
)
Widget iconButtonUseCase(BuildContext context) {
  final variant = context.knobs.list(
    label: 'Variant',
    options: GgIconButtonVariant.values,
    initialOption: GgIconButtonVariant.standard,
    labelBuilder: (v) => v.name,
  );

  final isEnabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );

  final semanticLabel = context.knobs.string(
    label: 'Semantic Label',
    initialValue: 'Add to favorites',
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: GgIconButton(
        icon: const Icon(Icons.favorite_rounded),
        semanticLabel: semanticLabel,
        variant: variant,
        onPressed: isEnabled ? () {} : null,
      ),
    ),
  );
}
