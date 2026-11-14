import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/theme_context_ext.dart';

/// Displays a brand-styled bottom sheet with top drag handle and safe area padding (ADR-017 §7).
Future<T?> showGgBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = false,
}) {
  final cs = context.colors;
  final spacing = context.tokens.spacing;
  final radius = context.tokens.radius;

  final reduceMotion = MediaQuery.disableAnimationsOf(context);

  return showModalBottomSheet<T>(
    context: context,
    sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
    isScrollControlled: isScrollControlled,
    showDragHandle: false,
    backgroundColor: cs.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(radius.lg)),
    ),
    builder: (ctx) {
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
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    key: const Key('gg_bottom_sheet_drag_handle'),
                    margin: EdgeInsets.symmetric(vertical: spacing.sm),
                    width: 32,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(radius.pill),
                    ),
                  ),
                ),
                if (title != null) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.lg,
                      vertical: spacing.xs,
                    ),
                    child: Text(
                      title,
                      style: ctx.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
                Flexible(child: builder(ctx)),
              ],
            ),
          ),
        ),
      );
    },
  );
}
