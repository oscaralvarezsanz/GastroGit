import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PreferencesController', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    ProviderContainer createContainer([SharedPreferences? sp]) {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(sp ?? prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test(
      'initializes with default values (ThemeMode.system and null locale)',
      () {
        final container = createContainer();
        final preferences = container.read(preferencesControllerProvider);

        expect(preferences.themeMode, equals(ThemeMode.system));
        expect(preferences.localeOverride, isNull);
      },
    );

    test('loads persisted themeMode and locale correctly', () async {
      SharedPreferences.setMockInitialValues({
        'pref.themeMode': 'dark',
        'pref.locale': 'es',
      });
      final customPrefs = await SharedPreferences.getInstance();
      final container = createContainer(customPrefs);

      final preferences = container.read(preferencesControllerProvider);
      expect(preferences.themeMode, equals(ThemeMode.dark));
      expect(preferences.localeOverride, equals(const Locale('es')));
    });

    test('setThemeMode updates state and persists value', () async {
      final container = createContainer();
      final controller = container.read(preferencesControllerProvider.notifier);

      await controller.setThemeMode(ThemeMode.light);

      expect(
        container.read(preferencesControllerProvider).themeMode,
        equals(ThemeMode.light),
      );
      expect(prefs.getString('pref.themeMode'), equals('light'));

      await controller.setThemeMode(ThemeMode.dark);

      expect(
        container.read(preferencesControllerProvider).themeMode,
        equals(ThemeMode.dark),
      );
      expect(prefs.getString('pref.themeMode'), equals('dark'));
    });

    test(
      'setLocale updates state, persists languageCode, and survives re-read',
      () async {
        final container = createContainer();
        final controller = container.read(
          preferencesControllerProvider.notifier,
        );

        await controller.setLocale(const Locale('en'));

        expect(
          container.read(preferencesControllerProvider).localeOverride,
          equals(const Locale('en')),
        );
        expect(prefs.getString('pref.locale'), equals('en'));

        // Re-read with fresh container pointing to same SharedPreferences
        final container2 = createContainer(prefs);
        expect(
          container2.read(preferencesControllerProvider).localeOverride,
          equals(const Locale('en')),
        );
      },
    );

    test(
      'setLocale(null) clears preference key to follow device locale',
      () async {
        SharedPreferences.setMockInitialValues({'pref.locale': 'es'});
        final customPrefs = await SharedPreferences.getInstance();
        final container = createContainer(customPrefs);

        expect(
          container.read(preferencesControllerProvider).localeOverride,
          equals(const Locale('es')),
        );

        final controller = container.read(
          preferencesControllerProvider.notifier,
        );
        await controller.setLocale(null);

        expect(
          container.read(preferencesControllerProvider).localeOverride,
          isNull,
        );
        expect(customPrefs.containsKey('pref.locale'), isFalse);
      },
    );
  });
}
