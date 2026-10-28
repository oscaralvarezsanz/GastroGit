import 'package:flutter/material.dart';

/// Motion durations and animation curves (ADR-017 §7).
class GastroMotion {
  const GastroMotion({
    this.fast = const Duration(milliseconds: 120),
    this.base = const Duration(milliseconds: 200),
    this.slow = const Duration(milliseconds: 320),
    this.enter = Easing.emphasizedDecelerate,
    this.exit = Curves.easeInCubic,
  });

  /// 120 ms — micro-interactions, toggles
  final Duration fast;

  /// 200 ms — base transitions, fades
  final Duration base;

  /// 320 ms — sheet expansion, page navigations
  final Duration slow;

  /// Easing.emphasizedDecelerate
  final Curve enter;

  /// Curves.easeInCubic
  final Curve exit;

  static const GastroMotion standard = GastroMotion();

  static const GastroMotion zero = GastroMotion(
    fast: Duration.zero,
    base: Duration.zero,
    slow: Duration.zero,
  );

  /// Returns [zero] if accessibility reduce-motion (`disableAnimations`) is active,
  /// otherwise returns [standard].
  static GastroMotion of(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return zero;
    }
    return standard;
  }
}
