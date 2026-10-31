import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/app_router.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

/// Root application widget configured with design system theme, dynamic preferences,
/// localization delegates, and GoRouter navigation (ADR-017, ADR-018).
class GastroGitApp extends ConsumerWidget {
  const GastroGitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: GastroTheme.light(),
      darkTheme: GastroTheme.dark(),
      themeMode: preferences.themeMode,
      locale: preferences.localeOverride,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (deviceLocale, supportedLocales) {
        if (deviceLocale?.languageCode.startsWith('es') ?? false) {
          return const Locale('es');
        }
        return const Locale('en');
      },
    );
  }
}
