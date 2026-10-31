import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Reusable contextual guest prompt displayed on auth-required tabs (e.g. My Recipes, Profile)
/// prompting guests to sign in or create an account while preserving navigation history via `?from=` (ADR-018 §6).
class GuestPromptView extends StatelessWidget {
  const GuestPromptView({
    super.key,
    required this.redirectUri,
    this.title,
    this.description,
    this.onSignIn,
    this.onSignUp,
  });

  /// The current URI to return to after authenticating (passed in `?from=`).
  final String redirectUri;

  /// Optional custom title headline.
  final String? title;

  /// Optional custom pitch message.
  final String? description;

  /// Optional override for the Sign In action.
  final VoidCallback? onSignIn;

  /// Optional override for the Sign Up action.
  final VoidCallback? onSignUp;

  void _handleSignIn(BuildContext context) {
    if (onSignIn != null) {
      onSignIn!();
      return;
    }
    final encodedFrom = Uri.encodeComponent(redirectUri);
    context.push('/sign-in?from=$encodedFrom');
  }

  void _handleSignUp(BuildContext context) {
    if (onSignUp != null) {
      onSignUp!();
      return;
    }
    final encodedFrom = Uri.encodeComponent(redirectUri);
    context.push('/sign-up?from=$encodedFrom');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final effectiveTitle = title ?? l10n.appName;
    final effectivePitch = description ?? l10n.appTagline;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: GastroSpacing.xlValue,
          vertical: GastroSpacing.xxlValue,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const GgIllustration(
                type: GgIllustrationType.welcome,
                height: 180,
              ),
              const SizedBox(height: GastroSpacing.xlValue),
              Text(
                effectiveTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: GastroSpacing.smValue),
              Text(
                effectivePitch,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: GastroSpacing.xxlValue),
              GgButton(
                label: l10n.actionSignIn,
                variant: GgButtonVariant.primary,
                expand: true,
                onPressed: () => _handleSignIn(context),
              ),
              const SizedBox(height: GastroSpacing.mdValue),
              GgButton(
                label: l10n.actionSignUp,
                variant: GgButtonVariant.secondary,
                expand: true,
                onPressed: () => _handleSignUp(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
