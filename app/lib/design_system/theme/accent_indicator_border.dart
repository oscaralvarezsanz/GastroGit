import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Rounded outlined indicator with a thick accent bar on its leading edge,
/// used by the navigation rail to mark the active destination.
class AccentIndicatorBorder extends RoundedRectangleBorder {
  const AccentIndicatorBorder({
    super.side,
    super.borderRadius,
    required this.accentColor,
    this.accentWidth = 3.5,
  });

  /// Color of the leading accent bar.
  final Color accentColor;

  /// Thickness of the leading accent bar.
  final double accentWidth;

  @override
  AccentIndicatorBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    Color? accentColor,
    double? accentWidth,
  }) {
    return AccentIndicatorBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
      accentColor: accentColor ?? this.accentColor,
      accentWidth: accentWidth ?? this.accentWidth,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return AccentIndicatorBorder(
      side: side.scale(t),
      borderRadius: borderRadius * t,
      accentColor: accentColor,
      accentWidth: accentWidth * t,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);

    final inset = math.min(10.0, rect.height * 0.28);
    final isRtl = textDirection == TextDirection.rtl;
    final left = isRtl ? rect.right - accentWidth : rect.left;
    final bar = RRect.fromLTRBR(
      left,
      rect.top + inset,
      left + accentWidth,
      rect.bottom - inset,
      Radius.circular(accentWidth / 2),
    );
    canvas.drawRRect(
      bar,
      Paint()
        ..color = accentColor
        ..style = ui.PaintingStyle.fill,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is AccentIndicatorBorder &&
        other.side == side &&
        other.borderRadius == borderRadius &&
        other.accentColor == accentColor &&
        other.accentWidth == accentWidth;
  }

  @override
  int get hashCode =>
      Object.hash(side, borderRadius, accentColor, accentWidth);
}
