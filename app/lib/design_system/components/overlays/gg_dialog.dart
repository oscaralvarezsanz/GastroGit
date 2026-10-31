import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/theme_context_ext.dart';

/// Displays a brand-styled modal dialog with title, content, and responsive actions (ADR-017 §7).
Future<T?> showGgDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  required Widget primaryAction,
  Widget? secondaryAction,
  bool destructive = false,
}) {
  final cs = context.colors;
  final spacing = context.tokens.spacing;
  final radius = context.tokens.radius;

  final reduceMotion = MediaQuery.disableAnimationsOf(context);

  Widget dialogBuilder(BuildContext ctx) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (Navigator.of(ctx).canPop()) {
            Navigator.of(ctx).pop();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: cs.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius.lg),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: EdgeInsets.all(spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ctx.text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: destructive ? cs.error : cs.onSurface,
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  Flexible(child: SingleChildScrollView(child: content)),
                  SizedBox(height: spacing.xl),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 360;
                      if (isCompact && secondaryAction != null) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            primaryAction,
                            SizedBox(height: spacing.xs),
                            secondaryAction,
                          ],
                        );
                      }

                      return Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: spacing.sm,
                        runSpacing: spacing.xs,
                        children: [?secondaryAction, primaryAction],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  if (reduceMotion) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: Duration.zero,
      pageBuilder: (ctx, anim, secAnim) => dialogBuilder(ctx),
      transitionBuilder: (ctx, anim, secAnim, child) => child,
    );
  }

  return showDialog<T>(context: context, builder: dialogBuilder);
}
