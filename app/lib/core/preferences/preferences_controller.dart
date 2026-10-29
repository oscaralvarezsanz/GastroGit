import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences_controller.g.dart';

/// SharedPreferences storage keys.
const String kPrefThemeModeKey = 'pref.themeMode';
const String kPrefLocaleKey = 'pref.locale';

/// Provides access to the platform [SharedPreferences] instance.
///
/// Must be overridden in [ProviderScope] at bootstrap.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden at bootstrap');
}

/// Manages persisted application preferences (theme mode and locale override).
@Riverpod(keepAlive: true)
class PreferencesController extends _$PreferencesController {
  @override
  AppPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawTheme = prefs.getString(kPrefThemeModeKey);
    final themeMode = switch (rawTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    final rawLocale = prefs.getString(kPrefLocaleKey);
    final localeOverride = rawLocale != null && rawLocale.isNotEmpty
        ? Locale(rawLocale)
        : null;

    return AppPreferences(
      themeMode: themeMode,
      localeOverride: localeOverride,
    );
  }

  /// Updates and persists the selected [ThemeMode].
  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(kPrefThemeModeKey, value);
    state = state.copyWith(themeMode: mode);
  }

  /// Updates and persists the locale override.
  /// Passing `null` removes the key so the app follows device locale.
  Future<void> setLocale(Locale? locale) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (locale == null) {
      await prefs.remove(kPrefLocaleKey);
      state = state.copyWith(localeOverride: null);
    } else {
      await prefs.setString(kPrefLocaleKey, locale.languageCode);
      state = state.copyWith(localeOverride: locale);
    }
  }
}
