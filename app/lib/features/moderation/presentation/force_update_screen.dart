import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';

/// Non-dismissible full-screen gate displayed when the running app version
/// is below `minSupportedAppVersion` (ADR-020 §5).
class ForceUpdateScreen extends ConsumerWidget {
  const ForceUpdateScreen({
    super.key,
    this.currentVersionOverride,
    this.minVersionOverride,
    this.latestVersionOverride,
    this.onRetryOverride,
  });

  final String? currentVersionOverride;
  final String? minVersionOverride;
  final String? latestVersionOverride;
  final VoidCallback? onRetryOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final policyAsync = ref.watch(clientPolicyControllerProvider);

    final updateState = policyAsync.valueOrNull;
    final currentVersion =
        currentVersionOverride ??
        (updateState is ClientUpdateRequired
            ? updateState.currentVersion
            : '0.0.1');
    final minVersion =
        minVersionOverride ??
        (updateState is ClientUpdateRequired
            ? updateState.minVersion
            : '1.0.0');
    final latestVersion =
        latestVersionOverride ??
        (updateState is ClientUpdateRequired
            ? updateState.latestVersion
            : minVersion);

    return PopScope(
      canPop: false,
      child: Scaffold(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          isDark ? BrandAssets.symbolDark : BrandAssets.symbol,
                          height: 36,
                          width: 36,
                        ),
                        const SizedBox(width: GastroSpacing.smValue),
                        SvgPicture.asset(
                          isDark
                              ? BrandAssets.wordmarkDark
                              : BrandAssets.wordmarkLight,
                          height: 24,
                        ),
                      ],
                    ),
                    const SizedBox(height: GastroSpacing.xxlValue),
                    const GgIllustration(
                      type: GgIllustrationType.error,
                      height: 180,
                    ),
                    const SizedBox(height: GastroSpacing.xlValue),
                    Text(
                      l10n.forceUpdateTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: GastroTypography.fontFamilyFraunces,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: GastroSpacing.mdValue),
                    Text(
                      l10n.forceUpdateMessage(
                        currentVersion,
                        minVersion,
                        latestVersion,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: GastroSpacing.xxlValue),
                    GgButton(
                      label: l10n.forceUpdateRetry,
                      variant: GgButtonVariant.primary,
                      expand: true,
                      isLoading: policyAsync.isLoading,
                      onPressed:
                          onRetryOverride ??
                          () => ref
                              .read(clientPolicyControllerProvider.notifier)
                              .retry(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
