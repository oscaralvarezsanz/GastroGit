import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../gg_tone.dart';

/// Full-width notification strip designed to sit under the app bar (ADR-017 §7).
class GgBanner extends StatelessWidget {
  const GgBanner({
    required this.message,
    super.key,
    this.tone = GgTone.neutral,
    this.icon,
    this.action,
    this.onDismiss,
  });

  /// The text message displayed in the banner.
  final String message;

  /// Semantic tone (warning for offline, error for critical failures).
  final GgTone tone;

  /// Optional leading icon widget (defaults to [tone.icon]).
  final Widget? icon;

  /// Optional trailing action widget.
  final Widget? action;

  /// Optional callback to dismiss the banner. When non-null, shows a close icon button.
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;

    final bgColor = tone.containerColor(context);
    final fgColor = tone.onContainerColor(context);

    final leadingIcon = icon ??
        Icon(
          tone.icon,
          size: 20,
          color: fgColor,
        );

    final children = <Widget>[
      leadingIcon,
      SizedBox(width: spacing.sm),
      Expanded(
        child: Text(
          message,
          style: context.text.bodyMedium?.copyWith(
            color: fgColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ];

    if (action != null) {
      children.add(SizedBox(width: spacing.sm));
      children.add(action!);
    }

    if (onDismiss != null) {
      children.add(SizedBox(width: spacing.xs));
      children.add(
        IconButton(
          icon: Icon(
            Icons.close_rounded,
            size: 20,
            color: fgColor,
          ),
          onPressed: onDismiss,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      label: message,
      child: Container(
        width: double.infinity,
        color: bgColor,
        padding: EdgeInsets.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.xs,
        ),
        child: Row(
          children: children,
        ),
      ),
    );
  }
}
