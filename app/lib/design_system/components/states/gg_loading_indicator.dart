import 'package:flutter/material.dart';
import '../../theme/theme_context_ext.dart';

/// Primary-coloured circular loading indicator with optional label and accessibility live-region (ADR-017 §7).
class GgLoadingIndicator extends StatelessWidget {
  const GgLoadingIndicator({
    super.key,
    this.size = 24.0,
    this.label,
  });

  /// Diameter of the circular progress indicator.
  final double size;

  /// Optional text label displayed below the indicator.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final spacing = context.tokens.spacing;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final indicator = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        value: reduceMotion ? 0.75 : null,
        valueColor: AlwaysStoppedAnimation(cs.primary),
      ),
    );

    Widget content = indicator;
    if (label != null && label!.isNotEmpty) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          indicator,
          SizedBox(height: spacing.xs),
          ExcludeSemantics(
            child: Text(
              label!,
              style: context.text.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    return Semantics(
      liveRegion: true,
      label: label ?? 'Loading',
      child: content,
    );
  }
}
