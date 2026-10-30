import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Illustrations',
  type: GgIllustration,
  path: '[Foundations]',
)
Widget illustrationUseCase(BuildContext context) {
  final selectedType = context.knobs.list(
    label: 'Illustration Type',
    options: GgIllustrationType.values,
    initialOption: GgIllustrationType.welcome,
    labelBuilder: (type) => type.name,
  );

  final size = context.knobs.double.slider(
    label: 'Size',
    initialValue: 180,
    min: 80,
    max: 300,
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: GgIllustration(
        type: selectedType,
        width: size,
        height: size,
      ),
    ),
  );
}
