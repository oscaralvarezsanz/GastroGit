import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  testWidgets('GgTextField forwards maxLines and minLines to TextField', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: GgTextField(
            label: 'Instructions',
            maxLines: 4,
            minLines: 2,
          ),
        ),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.maxLines, 4);
    expect(textField.minLines, 2);
  });
}
