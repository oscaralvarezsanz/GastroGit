import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Button', type: GgButton, path: '[Foundations]')
Widget buttonUseCase(BuildContext context) {
  final label = context.knobs.string(label: 'Label', initialValue: 'Continue');

  final variant = context.knobs.list(
    label: 'Variant',
    options: GgButtonVariant.values,
    initialOption: GgButtonVariant.primary,
    labelBuilder: (v) => v.name,
  );

  final size = context.knobs.list(
    label: 'Size',
    options: GgButtonSize.values,
    initialOption: GgButtonSize.m,
    labelBuilder: (s) => s.name,
  );

  final isEnabled = context.knobs.boolean(label: 'Enabled', initialValue: true);

  final isLoading = context.knobs.boolean(
    label: 'Loading',
    initialValue: false,
  );

  final showIcon = context.knobs.boolean(
    label: 'Leading Icon',
    initialValue: false,
  );

  final showTrailingIcon = context.knobs.boolean(
    label: 'Trailing Icon',
    initialValue: false,
  );

  final expand = context.knobs.boolean(
    label: 'Expand Full Width',
    initialValue: false,
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: GgButton(
        label: label,
        variant: variant,
        size: size,
        isLoading: isLoading,
        expand: expand,
        icon: showIcon
            ? const Icon(Icons.arrow_forward_rounded, size: 20)
            : null,
        trailingIcon: showTrailingIcon
            ? const Icon(Icons.check_rounded, size: 20)
            : null,
        onPressed: isEnabled ? () {} : null,
      ),
    ),
  );
}
