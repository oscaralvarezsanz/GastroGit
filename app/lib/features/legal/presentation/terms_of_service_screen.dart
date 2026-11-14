import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';

/// Publicly accessible Terms of Service screen (`/terms`) (ADR-018 §6, ADR-020).
class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(title: Text(l10n.legalTermsTitle)),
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
                          l10n.legalTermsTitle,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFamily: GastroTypography.fontFamilyFraunces,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.xsValue),
                        Text(
                          l10n.legalTermsUpdated,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: GastroSpacing.lgValue),
                        _TermsSectionCard(
                          title: l10n.legalTermsSection1Title,
                          body: l10n.legalTermsSection1Body,
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        _TermsSectionCard(
                          title: l10n.legalTermsSection2Title,
                          body: l10n.legalTermsSection2Body,
                        ),
                        const SizedBox(height: GastroSpacing.mdValue),
                        _TermsSectionCard(
                          title: l10n.legalTermsSection3Title,
                          body: l10n.legalTermsSection3Body,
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

class _TermsSectionCard extends StatelessWidget {
  const _TermsSectionCard({required this.title, required this.body});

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
