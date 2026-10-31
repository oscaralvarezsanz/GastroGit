import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/layout/max_width_box.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Shell placeholder screen for the Explore tab (replaced in Phase 4 Task 01).
class ExploreShellPlaceholderScreen extends StatelessWidget {
  const ExploreShellPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
      ),
      body: MaxWidthBox(
        child: Padding(
          padding: const EdgeInsets.all(GastroSpacing.lgValue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore Recipes',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: GastroSpacing.smValue),
              Text(
                'Browse recipes shared by the community across git branches and commit histories.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
