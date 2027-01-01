import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/domain/formatters/duration_formatter.dart';
import 'package:gastrogit/design_system/domain/formatters/quantity_formatter.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/photo_lightbox.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/recipes/domain/services/connected_step_parser.dart';

/// Connected cooking step card with rich inline @ingredient, [timer], and temp tokens (ADR-019 §4).
class ConnectedStepCard extends StatelessWidget {
  const ConnectedStepCard({
    required this.step,
    required this.currentIngredients,
    this.onIngredientTap,
    super.key,
  });

  final StepView step;
  final List<IngredientView> currentIngredients;
  final void Function(IngredientView ingredient)? onIngredientTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final tokens = ConnectedStepParser.parseInstruction(
      step.instruction,
      ingredients: currentIngredients,
    );

    final spans = <InlineSpan>[];
    for (final token in tokens) {
      switch (token) {
        case TextToken():
          spans.add(
            TextSpan(
              text: token.text,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurface,
                height: 1.5,
              ),
            ),
          );
        case IngredientMentionToken():
          final resolved = token.resolvedIngredient;
          if (resolved != null) {
            final formattedQty = QuantityFormatter.format(
              resolved.quantity,
              l10n,
              locale,
            );
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: InkWell(
                    onTap: onIngredientTap != null
                        ? () => onIngredientTap!(resolved)
                        : null,
                    borderRadius: BorderRadius.circular(
                      context.tokens.radius.sm,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          context.tokens.radius.sm,
                        ),
                        border: Border.all(
                          color: context.colors.outlineVariant,
                        ),
                      ),
                      child: Text(
                        '@${resolved.name} · $formattedQty',
                        style: context.text.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          } else {
            spans.add(
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(
                        context.tokens.radius.sm,
                      ),
                    ),
                    child: Text(
                      '@${token.slug}',
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        case TimerToken():
          final formattedDuration = DurationFormatter.format(
            token.durationSeconds,
            l10n,
          );
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(
                      context.tokens.radius.sm,
                    ),
                  ),
                  child: Text(
                    '⏱ $formattedDuration',
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          );
        case TemperatureToken():
          final unitStr = token.temperature.unit.name.toUpperCase();
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.tertiaryContainer,
                    borderRadius: BorderRadius.circular(
                      context.tokens.radius.sm,
                    ),
                  ),
                  child: Text(
                    '🌡 ${token.temperature.degrees}°$unitStr',
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.onTertiaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(GastroSpacing.mdValue),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(context.tokens.radius.md),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step number circle in Fraunces font
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${step.number}',
              style: TextStyle(
                fontFamily: GastroTypography.fontFamilyFraunces,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: context.colors.onSurface,
              ),
            ),
          ),
          const SizedBox(width: GastroSpacing.mdValue),

          // Instruction body with inline interactive widgets and optional photo
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(TextSpan(children: spans)),
                if (step.photo != null) ...[
                  const SizedBox(height: GastroSpacing.smValue),
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: GastroNetworkImage(
                      media: step.photo!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      borderRadius: context.tokens.radius.mdBorder,
                      onTap: () =>
                          PhotoLightbox.show(context, media: step.photo!),
                    ),
                  ),
                  if (step.photo!.altText != null &&
                      step.photo!.altText!.trim().isNotEmpty) ...[
                    const SizedBox(height: GastroSpacing.xsValue),
                    Text(
                      step.photo!.altText!.trim(),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
