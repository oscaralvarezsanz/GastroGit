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
  group('GastroGitApp Widget Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Widget createTestApp({
      AppEnvironment? env,
      SharedPreferences? sp,
      Locale? platformLocale,
    }) {
      final effectiveEnv =
          env ??
          const AppEnvironment(
            apiBaseUrl: 'http://localhost:8080',
            envName: EnvName.local,
            logLevel: Level.INFO,
          );

      return ProviderScope(
        overrides: [
          environmentProvider.overrideWithValue(effectiveEnv),
          sharedPreferencesProvider.overrideWithValue(sp ?? prefs),
        ],
        child: const GastroGitApp(),
      );
    }

    testWidgets(
      'pumps with es locale and shows localised appName and Spanish tagline',
      (tester) async {
        SharedPreferences.setMockInitialValues({'pref.locale': 'es'});
        final customPrefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(createTestApp(sp: customPrefs));
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(Scaffold).first);
        final l10n = AppLocalizations.of(context);
        expect(l10n.localeName, equals('es'));
        expect(l10n.appName, equals('GastroGit'));
        expect(
          l10n.appTagline,
          equals('Versiona tus recetas como si fueran código.'),
        );
      },
    );

    testWidgets(
      'switching preferences to dark updates Theme.of(context).brightness',
      (tester) async {
        final container = ProviderContainer(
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
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const GastroGitApp(),
          ),
        );
        await tester.pumpAndSettle();

        final lightContext = tester.element(find.byType(Scaffold).first);
        expect(Theme.of(lightContext).brightness, equals(Brightness.light));

        // Switch to dark mode
        await container
            .read(preferencesControllerProvider.notifier)
            .setThemeMode(ThemeMode.dark);
        await tester.pumpAndSettle();

        final darkContext = tester.element(find.byType(Scaffold).first);
        expect(Theme.of(darkContext).brightness, equals(Brightness.dark));
      },
    );

    testWidgets('displays LOCAL ribbon on local environment', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          env: const AppEnvironment(
            apiBaseUrl: 'http://localhost:8080',
            envName: EnvName.local,
            logLevel: Level.INFO,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsOneWidget);
      final banner = tester.widget<Banner>(find.byType(Banner));
      expect(banner.message, equals('LOCAL'));
    });

    testWidgets('does not display Banner on prod environment', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          env: const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.WARNING,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Banner), findsNothing);
    });
  });
}
