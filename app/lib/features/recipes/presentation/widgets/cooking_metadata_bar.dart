import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';

/// Renders cooking metadata (servings, prep/cook/total time, difficulty, notes).
class CookingMetadataBar extends StatelessWidget {
  const CookingMetadataBar({required this.metadata, super.key});

  final CookingMetadataView metadata;

  static GgTone _difficultyTone(String difficulty) {
    switch (difficulty.toLowerCase().trim()) {
      case 'easy':
      case 'fácil':
        return GgTone.success;
      case 'medium':
      case 'intermedio':
      case 'media':
        return GgTone.warning;
      case 'hard':
      case 'expert':
      case 'difícil':
        return GgTone.error;
      default:
        return GgTone.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totalMinutes =
        (metadata.prepTimeMinutes ?? 0) + (metadata.cookTimeMinutes ?? 0);
    final hasTotal =
        (metadata.prepTimeMinutes != null ||
            metadata.cookTimeMinutes != null) &&
        totalMinutes > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: GastroSpacing.smValue,
          runSpacing: GastroSpacing.smValue,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Servings chip
            GgChip(
              icon: const Icon(Icons.restaurant_outlined),
              label: l10n.labelServingsCount(metadata.servings),
              tone: GgTone.neutral,
            ),
            // Prep time chip
            if (metadata.prepTimeMinutes != null)
              GgChip(
                icon: const Icon(Icons.timer_outlined),
                label: l10n.labelPrepTime(metadata.prepTimeMinutes!),
                tone: GgTone.neutral,
              ),
            // Cook time chip
            if (metadata.cookTimeMinutes != null)
              GgChip(
                icon: const Icon(Icons.local_fire_department_outlined),
                label: l10n.labelCookTime(metadata.cookTimeMinutes!),
                tone: GgTone.neutral,
              ),
            // Total time chip
            if (hasTotal)
              GgChip(
                icon: const Icon(Icons.schedule_outlined),
                label: l10n.labelTotalTime(totalMinutes),
                tone: GgTone.neutral,
              ),
            // Difficulty chip
            GgChip(
              label: l10n.labelDifficulty(metadata.difficulty),
              tone: _difficultyTone(metadata.difficulty),
            ),
          ],
        ),
        if (metadata.notes != null && metadata.notes!.trim().isNotEmpty) ...[
          const SizedBox(height: GastroSpacing.mdValue),
          Text(
            l10n.labelChefHeadnote,
            style: context.text.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: GastroSpacing.xsValue),
          Text(
            metadata.notes!.trim(),
            style: context.text.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: context.colors.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}
