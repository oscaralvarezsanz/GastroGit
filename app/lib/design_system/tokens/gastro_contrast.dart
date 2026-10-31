import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Calculates the relative luminance of a [Color] following WCAG 2.1 specs.
double relativeLuminance(Color color) {
  double channel(double value) {
    return (value <= 0.04045)
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = channel(color.r);
  final g = channel(color.g);
  final b = channel(color.b);

  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/// Calculates the contrast ratio between two colors according to WCAG 2.1.
double contrastRatio(Color foreground, Color background) {
  final l1 = relativeLuminance(foreground);
  final l2 = relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Returns an accessible foreground color (defaulting to white or black) that
/// satisfies WCAG AA contrast (>= 4.5:1) against [background].
Color accessibleForegroundFor(
  Color background, {
  Color lightColor = const Color(0xFFFFFFFF),
  Color darkColor = const Color(0xFF000000),
}) {
  final lightRatio = contrastRatio(lightColor, background);
  return lightRatio >= 4.5 ? lightColor : darkColor;
}
