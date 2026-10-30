import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Text Field',
  type: GgTextField,
  path: '[Foundations]',
)
Widget textFieldUseCase(BuildContext context) {
  final label = context.knobs.string(
    label: 'Label',
    initialValue: 'Recipe Title',
  );

  final hint = context.knobs.string(
    label: 'Hint',
    initialValue: 'e.g. Grandma\'s Apple Pie',
  );

  final helper = context.knobs.string(
    label: 'Helper',
    initialValue: '',
  );

  final errorText = context.knobs.string(
    label: 'Error Text',
    initialValue: '',
  );

  final obscure = context.knobs.boolean(
    label: 'Obscure (Password)',
    initialValue: false,
  );

  final monospace = context.knobs.boolean(
    label: 'Monospace',
    initialValue: false,
  );

  final isEnabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: GgTextField(
          label: label,
          hint: hint.isNotEmpty ? hint : null,
          helper: helper.isNotEmpty ? helper : null,
          errorText: errorText.isNotEmpty ? errorText : null,
          obscure: obscure,
          monospace: monospace,
          enabled: isEnabled,
        ),
      ),
    ),
  );
}
