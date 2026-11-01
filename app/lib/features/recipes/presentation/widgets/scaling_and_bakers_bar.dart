import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Read-only display scaling and Baker's percentage bar (ADR-019 §5).
class ScalingAndBakersBar extends StatelessWidget {
  const ScalingAndBakersBar({
    required this.currentMultiplier,
    required this.currentServings,
    required this.baseServings,
    required this.hasMassAnchor,
    required this.isBakersPercentageActive,
    required this.onMultiplierSelected,
    required this.onServingsChanged,
    required this.onResetScaling,
    required this.onToggleBakersPercentage,
    super.key,
  });

  final double currentMultiplier;
  final int currentServings;
  final int baseServings;
  final bool hasMassAnchor;
  final bool isBakersPercentageActive;
  final ValueChanged<double> onMultiplierSelected;
  final ValueChanged<int> onServingsChanged;
  final VoidCallback onResetScaling;
  final VoidCallback onToggleBakersPercentage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isScaled = (currentMultiplier - 1.0).abs() > 0.001;
    final multiplierText = currentMultiplier % 1 == 0
        ? currentMultiplier.toInt().toString()
        : currentMultiplier.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: GastroSpacing.smValue,
          runSpacing: GastroSpacing.smValue,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Quick multipliers: 0.5x, 1x, 2x
            GgChip(
              label: '0.5×',
              selected: (currentMultiplier - 0.5).abs() < 0.01,
              onSelected: (_) => onMultiplierSelected(0.5),
            ),
            GgChip(
              label: '1×',
              selected: (currentMultiplier - 1.0).abs() < 0.01,
              onSelected: (_) => onMultiplierSelected(1.0),
            ),
            GgChip(
              label: '2×',
              selected: (currentMultiplier - 2.0).abs() < 0.01,
              onSelected: (_) => onMultiplierSelected(2.0),
            ),

            // Servings stepper container
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                border: Border.all(color: context.colors.outlineVariant),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 16),
                    tooltip: 'Decrease servings',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: currentServings > 1
                        ? () => onServingsChanged(currentServings - 1)
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      l10n.labelServingsCount(currentServings),
                      style: context.text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 16),
                    tooltip: 'Increase servings',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => onServingsChanged(currentServings + 1),
                  ),
                ],
              ),
            ),

            // Baker's percentage toggle (only when has mass anchor)
            if (hasMassAnchor)
              GgChip(
                label: l10n.labelBakersPercentage,
                icon: const Text('⚖️', style: TextStyle(fontSize: 14)),
                selected: isBakersPercentageActive,
                tone: GgTone.warning,
                onSelected: (_) => onToggleBakersPercentage(),
              ),
          ],
        ),

        // Scaled preview indicator row
        if (isScaled) ...[
          const SizedBox(height: GastroSpacing.smValue),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                ),
                child: Text(
                  l10n.scaledPreviewBadge(multiplierText),
                  style: context.text.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onTertiaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: GastroSpacing.smValue),
              InkWell(
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                onTap: onResetScaling,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    l10n.actionResetScaling,
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
