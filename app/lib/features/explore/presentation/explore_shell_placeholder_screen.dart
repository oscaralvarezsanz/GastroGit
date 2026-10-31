import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Shell placeholder screen for the Explore tab (replaced in Phase 4 Task 01).
class ExploreShellPlaceholderScreen extends StatelessWidget {
  const ExploreShellPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appName)),
      body: SingleChildScrollView(
        child: MaxWidthBox(
          child: Padding(
            padding: const EdgeInsets.all(GastroSpacing.lgValue),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.navExplore, style: theme.textTheme.headlineMedium),
                const SizedBox(height: GastroSpacing.smValue),
                Text(
                  l10n.appTagline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
