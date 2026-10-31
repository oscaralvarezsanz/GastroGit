import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/network/connectivity/offline_banner_host.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/widgets/env_ribbon.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

/// Root application widget configured with design system theme, dynamic preferences,
/// localization delegates, and environment ribbons.
class GastroGitApp extends ConsumerWidget {
  const GastroGitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesControllerProvider);

    return MaterialApp(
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
      builder: (context, child) {
        return EnvRibbon(
          child: OfflineBannerHost(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const _AppShellHome(),
    );
  }
}

class _AppShellHome extends StatelessWidget {
  const _AppShellHome();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.appTagline,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
