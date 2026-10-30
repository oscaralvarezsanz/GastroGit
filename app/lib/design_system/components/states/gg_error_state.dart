import 'package:flutter/material.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../theme/theme_context_ext.dart';
import '../buttons/gg_button.dart';
import '../illustrations/gg_illustration.dart';

/// Error state component supporting both full view and compact inline row variants (ADR-017 §7).
class GgErrorState extends StatelessWidget {
  const GgErrorState({
    required this.title,
    required this.message,
    super.key,
    this.onRetry,
    this.onBack,
    this.illustration = GgIllustrationType.error,
    this.compact = false,
  });

  /// Compact inline row variant constructor.
  const GgErrorState.compact({
    required this.message,
    this.title = 'Error',
    super.key,
    this.onRetry,
  })  : illustration = GgIllustrationType.error,
        compact = true,
        onBack = null;

  /// Primary error title.
  final String title;

  /// Detailed error explanation.
  final String message;

  /// Optional retry callback.
  final VoidCallback? onRetry;

  /// Optional back navigation callback (only shown in full variant).
  final VoidCallback? onBack;

  /// The illustration to display in full mode (defaults to [GgIllustrationType.error]).
  final GgIllustrationType illustration;

  /// Whether to render a compact inline row variant instead of a full screen view.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final l10n = context.l10n;

    if (compact) {
      return Container(
        padding: EdgeInsets.all(spacing.md),
        decoration: BoxDecoration(
          color: cs.errorContainer.withValues(alpha: 0.38),
          borderRadius: BorderRadius.circular(context.tokens.radius.md),
          border: Border.all(color: cs.error.withValues(alpha: 0.38)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: cs.error,
              size: 24,
            ),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: context.text.titleSmall?.copyWith(
                      color: cs.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    message,
                    style: context.text.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(width: spacing.md),
              GgButton(
                label: l10n.actionRetry,
                variant: GgButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      );
    }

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
                    color: cs.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Text(
                    message,
                    style: context.text.bodyLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (onRetry != null || onBack != null) ...[
                  SizedBox(height: spacing.xl),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onBack != null)
                        GgButton(
                          label: l10n.actionBack,
                          variant: GgButtonVariant.ghost,
                          onPressed: onBack,
                        ),
                      if (onBack != null && onRetry != null)
                        SizedBox(width: spacing.md),
                      if (onRetry != null)
                        GgButton(
                          label: l10n.actionRetry,
                          onPressed: onRetry,
                          variant: GgButtonVariant.secondary,
                        ),
                    ],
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
