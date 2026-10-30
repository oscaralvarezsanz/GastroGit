import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../gg_tone.dart';

/// Shows a brand-styled floating snackbar with [message], tone icon, and optional action (ADR-017 §7).
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showGgSnackbar(
  BuildContext context, {
  required String message,
  GgTone tone = GgTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final cs = context.colors;
  final spacing = context.tokens.spacing;
  final radius = context.tokens.radius;

  final snackBar = SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: cs.inverseSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius.sm),
    ),
    content: Row(
      children: [
        Icon(
          tone.icon,
          size: 20,
          color: cs.onInverseSurface,
        ),
        SizedBox(width: spacing.sm),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: cs.onInverseSurface,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    ),
    action: actionLabel != null
        ? SnackBarAction(
            label: actionLabel,
            textColor: cs.inversePrimary,
            onPressed: onAction ?? () {},
          )
        : null,
  );

  return ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
