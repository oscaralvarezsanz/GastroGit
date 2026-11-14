import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';

/// Public account-deletion information route (`/account-deletion`) satisfying
/// Google Play's external web account-deletion link requirement (ADR-014 §2.5, ADR-020).
class PublicAccountDeletionInfoScreen extends ConsumerWidget {
  const PublicAccountDeletionInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final isAuthenticated = authState.isAuthenticated;

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.legalDeletionTitle)),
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
                    maxWidth: 720,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.legalDeletionTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFamily: GastroTypography.fontFamilyFraunces,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.smValue),
                        Text(
                          l10n.legalDeletionIntro,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),
                        GgCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.legalDeletionErasedTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: GastroSpacing.xsValue),
                              Text(
                                l10n.legalDeletionErasedBody,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        GgCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.legalDeletionAnonymisedTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: GastroSpacing.xsValue),
                              Text(
                                l10n.legalDeletionAnonymisedBody,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xlValue),
                        GgButton(
                          label: isAuthenticated
                              ? l10n.legalDeletionCtaAuthenticated
                              : l10n.legalDeletionCtaGuest,
                          variant: GgButtonVariant.destructive,
                          expand: true,
                          onPressed: () {
                            if (isAuthenticated) {
                              context.push(AppRoutes.deleteAccount);
                            } else {
                              context.push(
                                AppRoutes.signInWithFrom(
                                  AppRoutes.deleteAccount,
                                ),
                              );
                            }
                          },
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
