import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/core/routing/app_routes.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';

/// Publicly accessible Privacy Policy screen (`/privacy`) (ADR-018 §6, ADR-020).
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.legalPrivacyTitle)),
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
                          l10n.legalPrivacyTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFamily: GastroTypography.fontFamilyFraunces,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xsValue),
                        Text(
                          l10n.legalPrivacyUpdated,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),
                        _LegalSectionCard(
                          title: l10n.legalPrivacySection1Title,
                          body: l10n.legalPrivacySection1Body,
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        _LegalSectionCard(
                          title: l10n.legalPrivacySection2Title,
                          body: l10n.legalPrivacySection2Body,
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        _LegalSectionCard(
                          title: l10n.legalPrivacySection3Title,
                          body: l10n.legalPrivacySection3Body,
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        _LegalSectionCard(
                          title: l10n.legalPrivacySection4Title,
                          body: l10n.legalPrivacySection4Body,
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),
                        Wrap(
                          spacing: GastroSpacing.mdValue,
                          runSpacing: GastroSpacing.smValue,
                          children: [
                            GgButton(
                              label: l10n.legalPrivacyExportCta,
                              variant: GgButtonVariant.secondary,
                              onPressed: () => context.push(AppRoutes.settings),
                            ),
                            GgButton(
                              label: l10n.legalPrivacyDeletionCta,
                              variant: GgButtonVariant.ghost,
                              onPressed: () =>
                                  context.push(AppRoutes.accountDeletion),
                            ),
                          ],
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

class _LegalSectionCard extends StatelessWidget {
  const _LegalSectionCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GgCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: GastroSpacing.xsValue),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
