import 'package:flutter/material.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../components/containers/gg_chip.dart';
import '../components/gg_tone.dart';
import '../theme/theme_context_ext.dart';
import 'formatters/quantity_formatter.dart';
import 'models/ingredient_view.dart';
import 'quantity_chip.dart';

/// GastroGit row widget displaying a single recipe ingredient (ADR-007, ADR-017 §8).
class IngredientRow extends StatelessWidget {
  const IngredientRow({
    super.key,
    required this.ingredient,
    this.dense = false,
    this.onTap,
    this.bakersPercentage,
  });

  final IngredientView ingredient;
  final bool dense;
  final VoidCallback? onTap;
  final double? bakersPercentage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final quantitySpelledOut = QuantityFormatter.formatSpelledOut(
      ingredient.quantity,
      l10n,
      locale,
    );

    // Build accessibility semantics label
    final parts = <String>[
      quantitySpelledOut,
      ingredient.name,
      if (ingredient.preparation != null &&
          ingredient.preparation!.trim().isNotEmpty)
        ingredient.preparation!.trim(),
      if (ingredient.anchor) l10n.labelAnchorIngredient,
      if (ingredient.optional) l10n.labelOptional,
    ];
    final semanticsLabel = parts.join(', ');

    final verticalPadding = dense ? 6.0 : 10.0;
    final isScaled = MediaQuery.textScalerOf(context).scale(1.0) >= 1.5;

    final String? bakersText = bakersPercentage != null
        ? '${bakersPercentage! % 1 == 0 ? bakersPercentage!.toInt() : bakersPercentage}%'
        : null;

    final Widget? bakersBadge = bakersText != null
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: ingredient.anchor
                  ? context.colors.tertiaryContainer
                  : context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(context.tokens.radius.pill),
              border: ingredient.anchor
                  ? Border.all(color: context.colors.tertiary, width: 1.0)
                  : null,
            ),
            child: Text(
              bakersText,
              style: context.tokens.mono.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ingredient.anchor
                    ? context.colors.onTertiaryContainer
                    : context.colors.onSurfaceVariant,
              ),
            ),
          )
        : null;

    final detailsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                ingredient.name,
                style: context.text.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: context.colors.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (ingredient.anchor) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.anchor_rounded,
                size: 16,
                color: context.colors.tertiary,
              ),
            ],
          ],
        ),
        if (ingredient.preparation != null &&
            ingredient.preparation!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              ingredient.preparation!,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: verticalPadding,
        ),
        child: isScaled
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      QuantityChip(
                        quantity: ingredient.quantity,
                        emphasis: ingredient.anchor
                            ? QuantityEmphasis.strong
                            : QuantityEmphasis.normal,
                      ),
                      if (bakersBadge != null) bakersBadge,
                      if (ingredient.optional)
                        GgChip(label: l10n.labelOptional, tone: GgTone.neutral),
                    ],
                  ),
                  const SizedBox(height: 8),
                  detailsColumn,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  QuantityChip(
                    quantity: ingredient.quantity,
                    emphasis: ingredient.anchor
                            ? QuantityEmphasis.strong
                            : QuantityEmphasis.normal,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: detailsColumn),
                  if (bakersBadge != null) ...[
                    const SizedBox(width: 8),
                    bakersBadge,
                  ],
                  if (ingredient.optional) ...[
                    const SizedBox(width: 8),
                    GgChip(label: l10n.labelOptional, tone: GgTone.neutral),
                  ],
                ],
              ),
      ),
    );

    return Semantics(
      label: semanticsLabel,
      button: onTap != null,
      container: true,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
                child: content,
              )
            : content,
      ),
    );
  }
}
