import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';
import '../buttons/gg_button.dart';
import '../illustrations/gg_illustration.dart';

/// Full empty state view with illustration, headline, message, and call-to-action (ADR-017 §7).
class GgEmptyState extends StatelessWidget {
  const GgEmptyState({
    required this.illustration,
    required this.title,
    super.key,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// The brand illustration to display.
  final GgIllustrationType illustration;

  /// Primary headline text.
  final String title;

  /// Optional descriptive message.
  final String? message;

  /// Optional action button label.
  final String? actionLabel;

  /// Optional action callback.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final showIllustration = constraints.maxHeight >= 360;

        return Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(spacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                if (showIllustration) ...[
                  GgIllustration(
                    type: illustration,
                    width: 200,
                    height: 200,
                  ),
                  SizedBox(height: spacing.lg),
                ],
                Text(
                  title,
                  style: context.text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (message != null && message!.isNotEmpty) ...[
                  SizedBox(height: spacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Text(
                      message!,
                      style: context.text.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  SizedBox(height: spacing.xl),
                  GgButton(
                    label: actionLabel!,
                    onPressed: onAction,
                    variant: GgButtonVariant.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
    );
  }
}
