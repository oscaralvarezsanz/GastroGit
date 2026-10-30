import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/components/inputs/gg_search_field.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Search Field',
  type: GgSearchField,
  path: '[Foundations]',
)
Widget searchFieldUseCase(BuildContext context) {
  final hint = context.knobs.string(
    label: 'Hint',
    initialValue: 'Search recipes by name, tag, or ingredient...',
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: GgSearchField(
          hint: hint,
        ),
      ),
    ),
  );
}
