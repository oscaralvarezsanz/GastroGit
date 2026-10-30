import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

/// Icon button visual variant (ADR-017 §7).
enum GgIconButtonVariant {
  standard,
  filled,
  tonal,
  outlined,
}

/// Brand icon button component with guaranteed >= 48x48 dp hit target and mandatory semantic label.
class GgIconButton extends StatelessWidget {
  const GgIconButton({
    required this.icon,
    required this.semanticLabel,
    super.key,
    this.onPressed,
    this.variant = GgIconButtonVariant.standard,
    this.tooltip,
  });

  /// The icon widget to display (typically 24 dp).
  final Widget icon;

  /// Required semantic label for accessibility and screen readers.
  final String semanticLabel;

  /// Optional tooltip message. Defaults to [semanticLabel].
  final String? tooltip;

  /// Callback when pressed. If null, the button is disabled.
  final VoidCallback? onPressed;

  /// Visual style variant.
  final GgIconButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final effectiveTooltip = tooltip ?? semanticLabel;

    Widget button;
    switch (variant) {
      case GgIconButtonVariant.standard:
        button = IconButton(
          icon: icon,
          onPressed: onPressed,
          tooltip: effectiveTooltip,
          iconSize: 24,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        );
      case GgIconButtonVariant.filled:
        button = IconButton.filled(
          icon: icon,
          onPressed: onPressed,
          tooltip: effectiveTooltip,
          iconSize: 24,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        );
      case GgIconButtonVariant.tonal:
        button = IconButton.filledTonal(
          icon: icon,
          onPressed: onPressed,
          tooltip: effectiveTooltip,
          iconSize: 24,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        );
      case GgIconButtonVariant.outlined:
        button = IconButton.outlined(
          icon: icon,
          onPressed: onPressed,
          tooltip: effectiveTooltip,
          iconSize: 24,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          style: ButtonStyle(
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.focused)) {
                return BorderSide(color: cs.primary, width: 2);
              }
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(color: cs.outline.withValues(alpha: 0.38));
              }
              return BorderSide(color: cs.outline);
            }),
          ),
        );
    }

    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: onPressed != null,
      onTap: onPressed,
      child: button,
    );
  }
}
