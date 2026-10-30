import 'package:flutter/material.dart';

/// Semantic tone for feedback, states, banners, and chips (ADR-017).
enum GgTone {
  neutral,
  info,
  success,
  warning,
  error;

  /// Returns the corresponding icon data for this tone.
  IconData get icon {
    return switch (this) {
      GgTone.neutral => Icons.info_outline_rounded,
      GgTone.info => Icons.info_rounded,
      GgTone.success => Icons.check_circle_rounded,
      GgTone.warning => Icons.warning_amber_rounded,
      GgTone.error => Icons.error_outline_rounded,
    };
  }

  /// Returns the container background color for this tone in the current theme context.
  Color containerColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return switch (this) {
      GgTone.neutral => cs.surfaceContainerHighest,
      GgTone.info => cs.primaryContainer,
      GgTone.success => cs.secondaryContainer,
      GgTone.warning => cs.tertiaryContainer,
      GgTone.error => cs.errorContainer,
    };
  }

  /// Returns the foreground text/icon color on top of [containerColor].
  Color onContainerColor(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return switch (this) {
      GgTone.neutral => cs.onSurfaceVariant,
      GgTone.info => cs.onPrimaryContainer,
      GgTone.success => cs.onSecondaryContainer,
      GgTone.warning => cs.onTertiaryContainer,
      GgTone.error => cs.onErrorContainer,
    };
  }
}
