import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';

/// Warm editorial callout widget for displaying a Chef's Tasting Note (ADR-019 §3).
class TastingNoteCallout extends StatelessWidget {
  const TastingNoteCallout({
    required this.tastingNote,
    super.key,
  });

  final String tastingNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final saffronColor = context.colors.tertiary;
    final bgColor = Color.alphaBlend(
      saffronColor.withValues(alpha: 0.08),
      context.colors.surface,
    );
    final borderColor = Color.alphaBlend(
      saffronColor.withValues(alpha: 0.35),
      context.colors.surface,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(GastroSpacing.mdValue),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(context.tokens.radius.md),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_quote_rounded,
                size: 20,
                color: saffronColor,
              ),
              const SizedBox(width: GastroSpacing.xsValue),
              Text(
                l10n.labelTastingNoteTitle,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: GastroSpacing.xsValue),
          Text(
            tastingNote,
            style: context.text.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: context.colors.onSurface,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
