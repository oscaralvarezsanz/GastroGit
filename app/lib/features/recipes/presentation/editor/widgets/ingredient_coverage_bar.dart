import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/recipes/domain/services/connected_step_parser.dart';

/// Shows live ingredient coverage across cooking steps (ADR-019 §4).
class IngredientCoverageBar extends StatelessWidget {
  const IngredientCoverageBar({
    required this.ingredients,
    required this.steps,
    super.key,
  });

  final List<IngredientView> ingredients;
  final List<StepView> steps;

  @override
  Widget build(BuildContext context) {
    if (ingredients.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final cs = context.colors;
    final unused = ConnectedStepParser.findUnusedIngredients(
      ingredients,
      steps,
    );

    final allCovered = unused.isEmpty;
    final bgColor = allCovered ? cs.primaryContainer : cs.tertiaryContainer;
    final fgColor = allCovered ? cs.onPrimaryContainer : cs.onTertiaryContainer;
    final icon = allCovered
        ? Icons.check_circle_outline_rounded
        : Icons.info_outline_rounded;

    final message = allCovered
        ? l10n.recipeEditorCoverageAllUsed
        : l10n.recipeEditorCoverageMissing(
            unused.map((i) => i.name).join(', '),
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: GastroSpacing.mdValue),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: GastroSpacing.mdValue,
          vertical: GastroSpacing.smValue,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(context.tokens.radius.sm),
          border: Border.all(
            color: allCovered
                ? cs.primary.withValues(alpha: 0.3)
                : cs.tertiary.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: fgColor, size: 20),
            const SizedBox(width: GastroSpacing.smValue),
            Expanded(
              child: Text(
                message,
                style: context.text.bodyMedium?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
