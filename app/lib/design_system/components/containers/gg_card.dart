import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

/// Brand card container with outline border, hover elevation, selected state,
/// and optional tap handling (ADR-017 §7).
class GgCard extends StatefulWidget {
  const GgCard({
    required this.child,
    super.key,
    this.onTap,
    this.padding,
    this.selected = false,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// Optional callback when tapped. When non-null, makes the card interactive with an InkWell.
  final VoidCallback? onTap;

  /// Inner padding. Defaults to `spacing.lg`.
  final EdgeInsetsGeometry? padding;

  /// Whether this card is in a selected state (renders a 2 px primary border).
  final bool selected;

  @override
  State<GgCard> createState() => _GgCardState();
}

class _GgCardState extends State<GgCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final elevation = context.tokens.elevation1;

    final effectivePadding = widget.padding ?? EdgeInsets.all(spacing.lg);
    final borderRadius = BorderRadius.circular(radius.md);

    final border = widget.selected
        ? Border.all(color: cs.primary, width: 2)
        : Border.all(color: cs.outlineVariant);

    final shadows = _isHovered ? elevation : null;

    Widget body = Padding(
      padding: effectivePadding,
      child: widget.child,
    );

    if (widget.onTap != null) {
      body = InkWell(
        borderRadius: borderRadius,
        onTap: widget.onTap,
        child: body,
      );
    }

    final decoration = BoxDecoration(
      color: cs.surface,
      borderRadius: borderRadius,
      border: border,
      boxShadow: shadows,
    );

    Widget card = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          child: body,
        ),
      ),
    );

    if (widget.onTap != null) {
      card = Semantics(
        button: true,
        enabled: true,
        child: card,
      );
    }

    return card;
  }
}
