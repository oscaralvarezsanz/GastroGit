import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../gg_tone.dart';

/// Brand chip component for filter and assist chips (ADR-017 §7).
class GgChip extends StatelessWidget {
  const GgChip({
    required this.label,
    super.key,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.tone = GgTone.neutral,
  });

  /// The text label of the chip.
  final String label;

  /// Optional leading icon widget.
  final Widget? icon;

  /// Whether the chip is selected.
  final bool selected;

  /// Callback when selection state changes.
  final ValueChanged<bool>? onSelected;

  /// Visual tone for coloring and feedback.
  final GgTone tone;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final borderRadius = BorderRadius.circular(radius.sm);

    final bgColor = selected
        ? tone.containerColor(context)
        : cs.surface;

    final fgColor = selected
        ? tone.onContainerColor(context)
        : cs.onSurface;

    final children = <Widget>[];
    if (icon != null) {
      children.add(
        IconTheme(
          data: IconThemeData(size: 16, color: fgColor),
          child: icon!,
        ),
      );
      children.add(SizedBox(width: spacing.xxs));
    }

    children.add(
      Text(
        label,
        style: context.text.labelMedium?.copyWith(
          color: fgColor,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    );

    Widget chip = Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: borderRadius,
        border: selected ? null : Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    );

    if (onSelected != null) {
      chip = InkWell(
        borderRadius: borderRadius,
        onTap: () => onSelected!(!selected),
        child: chip,
      );
    }

    return Semantics(
      button: onSelected != null,
      selected: selected,
      label: label,
      child: chip,
    );
  }
}
