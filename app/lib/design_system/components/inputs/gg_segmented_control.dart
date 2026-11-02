import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../../tokens/gastro_elevation.dart';
import '../../tokens/gastro_motion.dart';

/// Single option model for [GgSegmentedControl].
class GgSegmentedOption<T> {
  const GgSegmentedOption({
    required this.value,
    required this.label,
    this.icon,
    this.semanticLabel,
  });

  /// The value represented by this option.
  final T value;

  /// Text label displayed on the segment.
  final String label;

  /// Optional icon widget displayed before the label.
  final Widget? icon;

  /// Optional semantic label for accessibility screen readers.
  final String? semanticLabel;
}

/// Brand-styled segmented pill selector for sets of 2 to 4 options (ADR-017 §7).
class GgSegmentedControl<T> extends StatelessWidget {
  const GgSegmentedControl({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.label,
    this.enabled = true,
    this.errorText,
    super.key,
  });

  /// Static label displayed above the control.
  final String? label;

  /// List of 2 to 4 segmented options.
  final List<GgSegmentedOption<T>> options;

  /// Currently active selected value.
  final T selectedValue;

  /// Callback fired when an option is selected.
  final ValueChanged<T>? onChanged;

  /// Whether the control is interactive.
  final bool enabled;

  /// Optional error message displayed below.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: context.text.labelLarge?.copyWith(
              color: hasError
                  ? cs.error
                  : (enabled ? cs.onSurface : cs.onSurfaceVariant),
            ),
          ),
          SizedBox(height: spacing.xs),
        ],
        Container(
          padding: EdgeInsets.all(spacing.xs),
          decoration: BoxDecoration(
            color: enabled
                ? cs.surfaceVariant.withValues(alpha: 0.5)
                : cs.surfaceContainerHighest.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(radius.sm),
            border: Border.all(
              color: hasError
                  ? cs.error
                  : cs.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            children: [
              for (final opt in options)
                Expanded(
                  child: _SegmentItem<T>(
                    option: opt,
                    isSelected: opt.value == selectedValue,
                    enabled: enabled,
                    onTap: () {
                      if (enabled && opt.value != selectedValue) {
                        onChanged?.call(opt.value);
                      }
                    },
                    isDark: isDark,
                  ),
                ),
            ],
          ),
        ),
        if (hasError) ...[
          SizedBox(height: spacing.xxs),
          Row(
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: cs.error),
              SizedBox(width: spacing.xxs),
              Expanded(
                child: Text(
                  errorText!,
                  style: context.text.bodySmall?.copyWith(color: cs.error),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SegmentItem<T> extends StatelessWidget {
  const _SegmentItem({
    required this.option,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
    required this.isDark,
    super.key,
  });

  final GgSegmentedOption<T> option;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final motion = GastroMotion.of(context);

    final shadows = isSelected && enabled
        ? (isDark ? GastroElevation.darkLevel1 : GastroElevation.lightLevel1)
        : GastroElevation.level0;

    final textColor = !enabled
        ? cs.onSurfaceVariant.withValues(alpha: 0.38)
        : (isSelected ? cs.primary : cs.onSurfaceVariant);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label: option.semanticLabel ?? option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(radius.sm - 2),
          child: AnimatedContainer(
            duration: motion.fast,
            curve: motion.enter,
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.symmetric(
              vertical: spacing.xs,
              horizontal: spacing.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected ? cs.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(radius.sm - 2),
              boxShadow: shadows,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (option.icon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: textColor, size: 16),
                    child: option.icon!,
                  ),
                  SizedBox(width: spacing.xs),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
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
