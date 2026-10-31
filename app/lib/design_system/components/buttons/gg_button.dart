import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

/// Button visual variant (ADR-017 §7).
enum GgButtonVariant { primary, secondary, tonal, ghost, destructive }

/// Button size constraint (ADR-017 §7).
enum GgButtonSize {
  /// Medium — 48 dp height.
  m(48.0),

  /// Large — 56 dp height.
  l(56.0);

  const GgButtonSize(this.height);

  final double height;
}

/// Brand button component wrapping Material 3 buttons with token-based styling.
class GgButton extends StatelessWidget {
  const GgButton({
    required this.label,
    super.key,
    this.onPressed,
    this.variant = GgButtonVariant.primary,
    this.size = GgButtonSize.m,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
  });

  /// Button text label.
  final String label;

  /// Callback when pressed. If null or [isLoading] is true, the button is disabled.
  final VoidCallback? onPressed;

  /// Visual style variant.
  final GgButtonVariant variant;

  /// Size tier.
  final GgButtonSize size;

  /// Leading icon widget.
  final Widget? icon;

  /// Trailing icon widget.
  final Widget? trailingIcon;

  /// Whether the button is in a loading state.
  final bool isLoading;

  /// Whether the button expands to fill maximum horizontal width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final effectiveOnPressed = isLoading ? null : onPressed;

    final minHeight = size.height;
    final minWidth = expand ? double.infinity : 48.0;

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius.md),
    );

    // Focus outline: 2 px primary border when focused
    BorderSide? resolveSide(Set<WidgetState> states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: cs.primary, width: 2);
      }
      if (variant == GgButtonVariant.secondary) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: cs.outline.withValues(alpha: 0.38));
        }
        return BorderSide(color: cs.outline);
      }
      return null;
    }

    final buttonStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(minWidth, minHeight)),
      maximumSize: expand
          ? const WidgetStatePropertyAll(Size(double.infinity, double.infinity))
          : null,
      shape: WidgetStatePropertyAll(roundedShape),
      side: WidgetStateProperty.resolveWith(resolveSide),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: spacing.lg, vertical: spacing.xs),
      ),
    );

    Color spinnerColor;
    switch (variant) {
      case GgButtonVariant.primary:
        spinnerColor = cs.onPrimary;
      case GgButtonVariant.secondary:
        spinnerColor = cs.primary;
      case GgButtonVariant.tonal:
        spinnerColor = cs.onPrimaryContainer;
      case GgButtonVariant.ghost:
        spinnerColor = cs.primary;
      case GgButtonVariant.destructive:
        spinnerColor = cs.onError;
    }

    Widget content;
    if (isLoading) {
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          value: reduceMotion ? 0.75 : null,
          valueColor: AlwaysStoppedAnimation(spinnerColor),
        ),
      );
    } else {
      final children = <Widget>[];
      if (icon != null) {
        children.add(icon!);
        children.add(SizedBox(width: spacing.sm));
      }
      children.add(
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
      if (trailingIcon != null) {
        children.add(SizedBox(width: spacing.sm));
        children.add(trailingIcon!);
      }

      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      );
    }

    Widget button;
    switch (variant) {
      case GgButtonVariant.primary:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: buttonStyle,
          child: content,
        );
      case GgButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: buttonStyle,
          child: content,
        );
      case GgButtonVariant.tonal:
        button = FilledButton.tonal(
          onPressed: effectiveOnPressed,
          style: buttonStyle,
          child: content,
        );
      case GgButtonVariant.ghost:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: buttonStyle,
          child: content,
        );
      case GgButtonVariant.destructive:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: buttonStyle.copyWith(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return cs.onSurface.withValues(alpha: 0.12);
              }
              return cs.error;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return cs.onSurface.withValues(alpha: 0.38);
              }
              return cs.onError;
            }),
          ),
          child: content,
        );
    }

    if (expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    if (isLoading) {
      return Semantics(
        label: 'Loading',
        liveRegion: true,
        button: true,
        child: button,
      );
    }

    return button;
  }
}
