import 'package:flutter/material.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/l10n/l10n_ext.dart';
import 'package:gastrogit/design_system/domain/formatters/duration_formatter.dart';
import 'package:gastrogit/design_system/domain/formatters/quantity_formatter.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/design_system/tokens/gastro_typography.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';

/// Renders a culinary visual diff comparing two snapshots (ADR-019 §2, §3).
class CulinaryVisualDiffCard extends StatefulWidget {
  const CulinaryVisualDiffCard({
    required this.diff,
    this.parentShortHash,
    this.initiallyExpanded = true,
    super.key,
  });

  final CulinaryVisualDiff diff;
  final String? parentShortHash;
  final bool initiallyExpanded;

  @override
  State<CulinaryVisualDiffCard> createState() => _CulinaryVisualDiffCardState();
}

class _CulinaryVisualDiffCardState extends State<CulinaryVisualDiffCard> {
  late bool _expanded = widget.initiallyExpanded;

  String _formatTemp(TemperatureView? temp) {
    if (temp == null) return '';
    return '${temp.degrees}°${temp.unit.name.toUpperCase()}';
  }

  Widget _buildShiftRow(
    BuildContext context,
    IngredientShift shift,
    Locale locale,
  ) {
    final l10n = AppLocalizations.of(context);
    final Color borderColor;
    final Color bgColor;
    final Color fgColor;
    final String label;

    switch (shift.kind) {
      case IngredientShiftKind.swapped:
        borderColor = context.colors.tertiary;
        bgColor = context.colors.tertiaryContainer;
        fgColor = context.colors.onTertiaryContainer;
        final fromQty = QuantityFormatter.format(
          shift.before!.quantity,
          l10n,
          locale,
        );
        final toQty = QuantityFormatter.format(
          shift.after!.quantity,
          l10n,
          locale,
        );
        label =
            '⇄ ${shift.before!.name} $fromQty → ${shift.after!.name} $toQty';
      case IngredientShiftKind.blended:
        borderColor = context.colors.tertiary;
        bgColor = context.colors.tertiaryContainer;
        fgColor = context.colors.onTertiaryContainer;
        final fromQty = QuantityFormatter.format(
          shift.reducedFrom!.quantity,
          l10n,
          locale,
        );
        final toQty = QuantityFormatter.format(
          shift.reducedTo!.quantity,
          l10n,
          locale,
        );
        final addedQty = QuantityFormatter.format(
          shift.added!.quantity,
          l10n,
          locale,
        );
        label =
            '⇄ ${shift.reducedFrom!.name} $fromQty → ${shift.reducedTo!.name} $toQty + ${shift.added!.name} $addedQty';
      case IngredientShiftKind.increased:
        borderColor = context.colors.secondary;
        bgColor = context.colors.secondaryContainer;
        fgColor = context.colors.onSecondaryContainer;
        final beforeQty = QuantityFormatter.format(
          shift.before!.quantity,
          l10n,
          locale,
        );
        final afterQty = QuantityFormatter.format(
          shift.after!.quantity,
          l10n,
          locale,
        );
        final percentText = shift.deltaPercent != null
            ? ' (+${shift.deltaPercent!.toInt()}%)'
            : '';
        label = '+ ${shift.after!.name} · $beforeQty → $afterQty$percentText';
      case IngredientShiftKind.decreased:
        borderColor = context.colors.error;
        bgColor = context.colors.errorContainer;
        fgColor = context.colors.onErrorContainer;
        final beforeQty = QuantityFormatter.format(
          shift.before!.quantity,
          l10n,
          locale,
        );
        final afterQty = QuantityFormatter.format(
          shift.after!.quantity,
          l10n,
          locale,
        );
        final percentText = shift.deltaPercent != null
            ? ' (${shift.deltaPercent!.toInt()}%)'
            : '';
        label = '− ${shift.after!.name} · $beforeQty → $afterQty$percentText';
      case IngredientShiftKind.added:
        borderColor = context.colors.secondary;
        bgColor = context.colors.secondaryContainer;
        fgColor = context.colors.onSecondaryContainer;
        final afterQty = QuantityFormatter.format(
          shift.after!.quantity,
          l10n,
          locale,
        );
        label = '+ ${shift.after!.name} · $afterQty';
      case IngredientShiftKind.removed:
        borderColor = context.colors.error;
        bgColor = context.colors.errorContainer;
        fgColor = context.colors.onErrorContainer;
        final beforeQty = QuantityFormatter.format(
          shift.before!.quantity,
          l10n,
          locale,
        );
        label = '− ${shift.before!.name} · $beforeQty';
      case IngredientShiftKind.noteChanged:
        borderColor = context.colors.outline;
        bgColor = context.colors.surfaceContainerHighest;
        fgColor = context.colors.onSurfaceVariant;
        label = '✎ ${shift.after!.name} · ${shift.after!.preparation ?? ""}';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: GastroSpacing.xsValue),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(context.tokens.radius.sm),
        border: Border(left: BorderSide(color: borderColor, width: 3.5)),
      ),
      child: Text(
        label,
        style: context.text.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: fgColor,
        ),
      ),
    );
  }

  Widget _buildTechniqueDelta(BuildContext context, TechniqueDelta delta) {
    final l10n = AppLocalizations.of(context);
    final badges = <Widget>[];

    for (final badge in delta.badges) {
      switch (badge) {
        case TempDelta():
          badges.add(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Text(
                '🌡 ${_formatTemp(badge.from)} → ${_formatTemp(badge.to)}',
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onTertiaryContainer,
                ),
              ),
            ),
          );
        case TimingDelta():
          final fromStr = badge.fromSeconds != null
              ? DurationFormatter.format(badge.fromSeconds!, l10n)
              : '?';
          final toStr = badge.toSeconds != null
              ? DurationFormatter.format(badge.toSeconds!, l10n)
              : '?';
          badges.add(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.secondaryContainer,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Text(
                '⏱ $fromStr → $toStr',
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSecondaryContainer,
                ),
              ),
            ),
          );
        case OrderDelta():
          badges.add(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Text(
                '↕ Step ${badge.fromNumber} → Step ${badge.toNumber}',
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          );
        case InstructionDelta():
          badges.add(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Text(
                '✎ Step updated',
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          );
        case PhotoDelta():
          final label = badge.from == null
              ? '📷 Photo added'
              : badge.to == null
              ? '📷 Photo removed'
              : '📷 Photo updated';
          badges.add(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              ),
              child: Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          );
      }
    }

    if (delta.addedStep != null) {
      badges.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: context.colors.secondaryContainer,
            borderRadius: BorderRadius.circular(context.tokens.radius.sm),
          ),
          child: Text(
            '+ Step added',
            style: context.text.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.colors.onSecondaryContainer,
            ),
          ),
        ),
      );
    } else if (delta.removedStep != null) {
      badges.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: context.colors.errorContainer,
            borderRadius: BorderRadius.circular(context.tokens.radius.sm),
          ),
          child: Text(
            '− Step removed',
            style: context.text.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: context.colors.onErrorContainer,
            ),
          ),
        ),
      );
    }

    final stepNum =
        delta.stepNumber ??
        delta.addedStep?.number ??
        delta.removedStep?.number;

    return Padding(
      padding: const EdgeInsets.only(bottom: GastroSpacing.smValue),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (stepNum != null) ...[
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$stepNum',
                style: const TextStyle(
                  fontFamily: GastroTypography.fontFamilyFraunces,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: GastroSpacing.smValue),
          ],
          Expanded(
            child: Wrap(
              spacing: GastroSpacing.xsValue,
              runSpacing: GastroSpacing.xsValue,
              children: badges,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final diff = widget.diff;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(context.tokens.radius.md),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row with toggle
          InkWell(
            borderRadius: BorderRadius.vertical(
              top: context.tokens.radius.mdRadius,
            ),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(GastroSpacing.mdValue),
              child: Row(
                children: [
                  Icon(
                    Icons.compare_arrows_rounded,
                    color: context.colors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: GastroSpacing.smValue),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: GastroSpacing.xsValue,
                      children: [
                        Text(
                          l10n.labelWhatChangedTitle,
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colors.onSurface,
                          ),
                        ),
                        if (widget.parentShortHash != null)
                          Text(
                            '(vs ${widget.parentShortHash})',
                            style: context.tokens.mono.copyWith(
                              fontSize: 12,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: GastroSpacing.xsValue),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: context.colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),

          // Collapsible body
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(GastroSpacing.mdValue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover Photo Changed
                  if (diff.coverPhotoChanged) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          context.tokens.radius.sm,
                        ),
                        border: Border(
                          left: BorderSide(
                            color: context.colors.primary,
                            width: 3.5,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                            color: context.colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: GastroSpacing.xsValue),
                          Flexible(
                            child: Text(
                              l10n.recipeDiffCoverPhotoChanged,
                              style: context.text.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (diff.ingredientShifts.isNotEmpty ||
                        diff.techniqueDeltas.isNotEmpty ||
                        diff.metadataDeltas.isNotEmpty)
                      const SizedBox(height: GastroSpacing.mdValue),
                  ],

                  // Ingredient Shifts
                  if (diff.ingredientShifts.isNotEmpty) ...[
                    Text(
                      l10n.sectionIngredientShifts,
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    ...diff.ingredientShifts.map(
                      (shift) => _buildShiftRow(context, shift, locale),
                    ),
                    const SizedBox(height: GastroSpacing.mdValue),
                  ],

                  // Technique Deltas
                  if (diff.techniqueDeltas.isNotEmpty) ...[
                    Text(
                      l10n.sectionTechniqueDeltas,
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    ...diff.techniqueDeltas.map(
                      (delta) => _buildTechniqueDelta(context, delta),
                    ),
                    const SizedBox(height: GastroSpacing.mdValue),
                  ],

                  // Metadata Deltas
                  if (diff.metadataDeltas.isNotEmpty) ...[
                    Text(
                      l10n.sectionMetadataDeltas,
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: GastroSpacing.xsValue),
                    Wrap(
                      spacing: GastroSpacing.xsValue,
                      runSpacing: GastroSpacing.xsValue,
                      children: diff.metadataDeltas.map((meta) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              context.tokens.radius.sm,
                            ),
                          ),
                          child: Text(
                            '${meta.field}: ${meta.from} → ${meta.to}',
                            style: context.text.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: context.colors.onSurface,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
