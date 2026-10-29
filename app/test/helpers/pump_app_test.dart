import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'pump_app.dart';

void main() {
  testWidgets('pumpGastro renders widget with theme, locale and textScaler', (
    tester,
  ) async {
    late BuildContext capturedContext;

    await tester.pumpGastro(
      Builder(
        builder: (context) {
          capturedContext = context;
          final l10n = AppLocalizations.of(context);
          return Text('Hello ${l10n.appName}');
        },
      ),
      theme: GastroTheme.dark(),
      locale: const Locale('es'),
      textScale: 1.5,
    );

    expect(find.text('Hello GastroGit'), findsOneWidget);
    expect(Theme.of(capturedContext).brightness, Brightness.dark);
    expect(Localizations.localeOf(capturedContext).languageCode, 'es');
    expect(MediaQuery.textScalerOf(capturedContext).scale(10), 15.0);
  });
}
