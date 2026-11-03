import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Editorial welcome screen presenting brand identity and guest entry points (ADR-017, ADR-018 §6).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.from});

  final String? from;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final wordmarkAsset = isDark
        ? BrandAssets.wordmarkDark
        : BrandAssets.wordmarkLight;

    final signUpRoute = from != null
        ? AppRoutes.signUpWithFrom(from!)
        : AppRoutes.signUp;
    final signInRoute = from != null
        ? AppRoutes.signInWithFrom(from!)
        : AppRoutes.signIn;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: GastroSpacing.xlValue,
              vertical: GastroSpacing.xxlValue,
            ),
            child: MaxWidthBox(
              maxWidth: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Brand Header: Fork Graph Symbol + GastroGit Wordmark
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        isDark ? BrandAssets.symbolDark : BrandAssets.symbol,
                        height: 36,
                        width: 36,
                      ),
                      const SizedBox(width: GastroSpacing.smValue),
                      SvgPicture.asset(wordmarkAsset, height: 24),
                    ],
                  ),
                  const SizedBox(height: GastroSpacing.xxlValue),

                  // Hero Illustration
                  const GgIllustration(
                    type: GgIllustrationType.welcome,
                    height: 180,
                  ),
                  const SizedBox(height: GastroSpacing.xlValue),

                  // Tagline Headline
                  Text(
                    l10n.authWelcomePitch,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontFamily: 'Fraunces',
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: GastroSpacing.xxlValue),

                  // Primary CTA: Create Account
                  GgButton(
                    label: l10n.authCreateAccount,
                    variant: GgButtonVariant.primary,
                    expand: true,
                    onPressed: () => context.push(signUpRoute),
                  ),
                  const SizedBox(height: GastroSpacing.mdValue),

                  // Secondary CTA: Sign In
                  GgButton(
                    label: l10n.authSignInCTA,
                    variant: GgButtonVariant.secondary,
                    expand: true,
                    onPressed: () => context.push(signInRoute),
                  ),
                  const SizedBox(height: GastroSpacing.mdValue),

                  // Ghost CTA: Browse as Guest
                  GgButton(
                    label: l10n.authBrowseAsGuest,
                    variant: GgButtonVariant.ghost,
                    expand: true,
                    onPressed: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: GastroSpacing.xxlValue),

                  // Legal Links Footer
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => _showPolicyDialog(
                          context,
                          l10n.authPrivacyPolicy,
                          'GastroGit respects your privacy. All your recipe data is your own. We do not sell personal data or track activity across third-party apps.',
                        ),
                        child: Text(
                          l10n.authPrivacyPolicy,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text(
                        ' • ',
                        style: TextStyle(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _showPolicyDialog(
                          context,
                          l10n.authTermsOfService,
                          'By using GastroGit, you agree to treat fellow chefs with respect, honor open-source recipe licenses, and preserve culinary provenance.',
                        ),
                        child: Text(
                          l10n.authTermsOfService,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
