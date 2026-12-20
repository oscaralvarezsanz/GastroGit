import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/app.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app boots and shows the product name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          environmentProvider.overrideWithValue(
            const AppEnvironment(
              apiBaseUrl: 'http://localhost:8080',
              envName: EnvName.local,
              logLevel: Level.INFO,
            ),
          ),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const GastroGitApp(),
      ),
    );
    await tester.pumpAndSettle();

    final scaffoldFinder = find.byType(Scaffold);
    expect(scaffoldFinder, findsWidgets);
    final l10n = AppLocalizations.of(tester.element(scaffoldFinder.first));
    expect(l10n.appName, equals('GastroGit'));
  });
}
