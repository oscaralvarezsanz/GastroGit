import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/data_export_sheet.dart';

/// Settings screen for managing appearance, locale, legal information, and account actions (ADR-014, ADR-017, ADR-018).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showPolicyDialog(BuildContext context, String title, String body) {
    showGgDialog<void>(
      context: context,
      title: title,
      content: Text(body, style: Theme.of(context).textTheme.bodyMedium),
      primaryAction: GgButton(
        label: context.l10n.actionCancel,
        variant: GgButtonVariant.primary,
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showGgDialog<void>(
      context: context,
      title: l10n.settingsSignOutConfirmTitle,
      content: Text(
        l10n.settingsSignOutConfirmMessage,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      secondaryAction: GgButton(
        label: l10n.actionCancel,
        variant: GgButtonVariant.ghost,
        onPressed: () => Navigator.of(context).pop(),
      ),
      primaryAction: GgButton(
        label: l10n.settingsSignOut,
        variant: GgButtonVariant.primary,
        onPressed: () async {
          Navigator.of(context).pop();
          await ref.read(authControllerProvider.notifier).signOut();
          if (context.mounted) {
            context.go(AppRoutes.welcome);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final prefs = ref.watch(preferencesControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final prefsNotifier = ref.read(preferencesControllerProvider.notifier);

    final user = switch (authState) {
      AuthAuthenticated(:final user) => user,
      _ => null,
    };

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.settingsTitle)),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: GastroSpacing.lgValue,
                  vertical: GastroSpacing.mdValue,
                ),
                child: Center(
                  child: MaxWidthBox(
                    maxWidth: 640,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Account Section
                        _SectionHeader(title: l10n.settingsAccount),
                        GgCard(
                          child: Padding(
                            padding: const EdgeInsets.all(
                              GastroSpacing.mdValue,
                            ),
                            child: user != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          ChefChip(
                                            handle: user.handle,
                                            displayName: user.displayName,
                                          ),
                                          TextButton.icon(
                                            icon: const Icon(
                                              Icons.logout,
                                              size: 18,
                                            ),
                                            label: Text(l10n.settingsSignOut),
                                            onPressed: () =>
                                                _confirmSignOut(context, ref),
                                          ),
                                        ],
                                      ),
                                      const Divider(
                                        height: GastroSpacing.xlValue,
                                      ),
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const Icon(
                                          Icons.block_outlined,
                                        ),
                                        title: Text(l10n.settingsBlockedChefs),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                        ),
                                        onTap: () => context.push(
                                          AppRoutes.blockedUsers,
                                        ),
                                      ),
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const Icon(
                                          Icons.download_outlined,
                                        ),
                                        title: Text(l10n.settingsExportData),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                        ),
                                        onTap: () =>
                                            showDataExportSheet(context),
                                      ),
                                      InkWell(
                                        onTap: () => context.push(
                                          AppRoutes.deleteAccount,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          context.tokens.radius.sm,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_forever_rounded,
                                                color: context.colors.error,
                                                size: 20,
                                              ),
                                              const SizedBox(
                                                width: GastroSpacing.smValue,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  l10n.settingsDeleteAccount,
                                                  style: context.text.bodyMedium
                                                      ?.copyWith(
                                                        color: context
                                                            .colors
                                                            .error,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Icon(
                                                Icons.chevron_right_rounded,
                                                color: context.colors.error,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.settingsGuestNotSignedIn,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.settingsGuestSignInPrompt,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(
                                        height: GastroSpacing.mdValue,
                                      ),
                                      GgButton(
                                        label: l10n.actionSignIn,
                                        variant: GgButtonVariant.primary,
                                        onPressed: () => context.push(
                                          AppRoutes.signInWithFrom(
                                            AppRoutes.settings,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),

                        // 2. Appearance Section
                        _SectionHeader(title: l10n.settingsAppearance),
                        GgCard(
                          child: Column(
                            children: [
                              RadioListTile<ThemeMode>(
                                title: Text(l10n.settingsThemeSystem),
                                value: ThemeMode.system,
                                groupValue: prefs.themeMode,
                                onChanged: (val) {
                                  if (val != null)
                                    prefsNotifier.setThemeMode(val);
                                },
                              ),
                              RadioListTile<ThemeMode>(
                                title: Text(l10n.settingsThemeLight),
                                value: ThemeMode.light,
                                groupValue: prefs.themeMode,
                                onChanged: (val) {
                                  if (val != null)
                                    prefsNotifier.setThemeMode(val);
                                },
                              ),
                              RadioListTile<ThemeMode>(
                                title: Text(l10n.settingsThemeDark),
                                value: ThemeMode.dark,
                                groupValue: prefs.themeMode,
                                onChanged: (val) {
                                  if (val != null)
                                    prefsNotifier.setThemeMode(val);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),

                        // 3. Language Section
                        _SectionHeader(title: l10n.settingsLanguage),
                        GgCard(
                          child: Column(
                            children: [
                              RadioListTile<String?>(
                                title: Text(l10n.settingsLangSystem),
                                value: null,
                                groupValue: prefs.localeOverride?.languageCode,
                                onChanged: (_) => prefsNotifier.setLocale(null),
                              ),
                              RadioListTile<String?>(
                                title: Text(l10n.settingsLangEn),
                                value: 'en',
                                groupValue: prefs.localeOverride?.languageCode,
                                onChanged: (_) =>
                                    prefsNotifier.setLocale(const Locale('en')),
                              ),
                              RadioListTile<String?>(
                                title: Text(l10n.settingsLangEs),
                                value: 'es',
                                groupValue: prefs.localeOverride?.languageCode,
                                onChanged: (_) =>
                                    prefsNotifier.setLocale(const Locale('es')),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),

                        // 4. About & Legal Section
                        _SectionHeader(title: l10n.settingsAboutLegal),
                        GgCard(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.privacy_tip_outlined),
                                title: Text(l10n.authPrivacyPolicy),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                onTap: () => _showPolicyDialog(
                                  context,
                                  l10n.authPrivacyPolicy,
                                  'GastroGit respects your privacy. All your recipe data is your own. We do not sell personal data or track activity across third-party apps.',
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.description_outlined),
                                title: Text(l10n.authTermsOfService),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                onTap: () => _showPolicyDialog(
                                  context,
                                  l10n.authTermsOfService,
                                  'By using GastroGit, you agree to treat fellow chefs with respect, honor open-source recipe licenses, and preserve culinary provenance.',
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.article_outlined),
                                title: Text(l10n.settingsLicenses),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                ),
                                onTap: () => showLicensePage(
                                  context: context,
                                  applicationName: l10n.appName,
                                  applicationLegalese:
                                      'Version control for recipes',
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.info_outline),
                                title: Text(l10n.settingsAppVersion),
                                trailing: Text(
                                  'v${const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0')}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: GastroSpacing.xsValue),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
