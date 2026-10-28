import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../tokens/gastro_colors.dart';
import '../tokens/gastro_elevation.dart';
import '../tokens/gastro_radius.dart';
import '../tokens/gastro_spacing.dart';
import '../tokens/gastro_typography.dart';

/// ThemeExtension exposing brand-specific tokens that are not part of standard
/// Material 3 ThemeData (ADR-017 §7, Task 02 §4.2).
class GastroTokens extends ThemeExtension<GastroTokens> {
  const GastroTokens({
    required this.lanes,
    required this.success,
    required this.warning,
    required this.addition,
    required this.removal,
    required this.spacing,
    required this.radius,
    required this.elevation1,
    required this.elevation2,
    required this.mono,
    required this.monoSmall,
    required this.tabular,
  });

  /// Factory for light theme tokens.
  factory GastroTokens.light(TextTheme textTheme) {
    return GastroTokens.fromPalette(
      palette: GastroColors.light,
      textTheme: textTheme,
      elevation1: GastroElevation.lightLevel1,
      elevation2: GastroElevation.lightLevel2,
    );
  }

  /// Factory for dark theme tokens.
  factory GastroTokens.dark(TextTheme textTheme) {
    return GastroTokens.fromPalette(
      palette: GastroColors.dark,
      textTheme: textTheme,
      elevation1: GastroElevation.darkLevel1,
      elevation2: GastroElevation.darkLevel2,
    );
  }

  /// Factory for constructing tokens from a [GastroColorPalette].
  factory GastroTokens.fromPalette({
    required GastroColorPalette palette,
    required TextTheme textTheme,
    required List<BoxShadow> elevation1,
    required List<BoxShadow> elevation2,
  }) {
    final bodyMedium = textTheme.bodyMedium ?? const TextStyle();

    return GastroTokens(
      lanes: palette.lanes,
      success: palette.secondary,
      warning: palette.tertiary,
      addition: palette.secondary,
      removal: palette.primary,
      spacing: GastroSpacing.standard,
      radius: GastroRadius.standard,
      elevation1: elevation1,
      elevation2: elevation2,
      mono: GastroTypography.mono.copyWith(color: palette.onSurface),
      monoSmall: GastroTypography.monoSmall.copyWith(color: palette.onSurface),
      tabular: GastroTypography.tabular(bodyMedium),
    );
  }

  /// Cycling branch lane colors (Tomato, Basil, Saffron Deep, Plum, Ocean, Paprika).
  final List<Color> lanes;

  /// Success color (= secondary / Basil)
  final Color success;

  /// Warning color (= tertiary / Saffron)
  final Color warning;

  /// Diff addition color (= secondary / Basil, reserved for Phase 6)
  final Color addition;

  /// Diff removal color (= primary / Tomato, reserved for Phase 6)
  final Color removal;

  /// Spacing scale
  final GastroSpacing spacing;

  /// Corner radius scale & border helpers
  final GastroRadius radius;

  /// Elevation 1 box shadows (raised cards)
  final List<BoxShadow> elevation1;

  /// Elevation 2 box shadows (sheets, menus, dialogs)
  final List<BoxShadow> elevation2;

  /// JetBrains Mono 500 13/20
  final TextStyle mono;

  /// JetBrains Mono 500 12/16
  final TextStyle monoSmall;

  /// BodyMedium with tabular figures enabled for recipe quantities
  final TextStyle tabular;

  @override
  GastroTokens copyWith({
    List<Color>? lanes,
    Color? success,
    Color? warning,
    Color? addition,
    Color? removal,
    GastroSpacing? spacing,
    GastroRadius? radius,
    List<BoxShadow>? elevation1,
    List<BoxShadow>? elevation2,
    TextStyle? mono,
    TextStyle? monoSmall,
    TextStyle? tabular,
  }) {
    return GastroTokens(
      lanes: lanes ?? this.lanes,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      addition: addition ?? this.addition,
      removal: removal ?? this.removal,
      spacing: spacing ?? this.spacing,
      radius: radius ?? this.radius,
      elevation1: elevation1 ?? this.elevation1,
      elevation2: elevation2 ?? this.elevation2,
      mono: mono ?? this.mono,
      monoSmall: monoSmall ?? this.monoSmall,
      tabular: tabular ?? this.tabular,
    );
  }

  @override
  GastroTokens lerp(ThemeExtension<GastroTokens>? other, double t) {
    if (other is! GastroTokens) {
      return this;
    }
    if (t == 0.0) return this;
    if (t == 1.0) return other;

    final lerpedLanes = <Color>[];
    final count = math.min(lanes.length, other.lanes.length);
    for (int i = 0; i < count; i++) {
      lerpedLanes.add(Color.lerp(lanes[i], other.lanes[i], t) ?? lanes[i]);
    }

    return GastroTokens(
      lanes: lerpedLanes,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      addition: Color.lerp(addition, other.addition, t) ?? addition,
      removal: Color.lerp(removal, other.removal, t) ?? removal,
      spacing: t < 0.5 ? spacing : other.spacing,
      radius: t < 0.5 ? radius : other.radius,
      elevation1:
          BoxShadow.lerpList(elevation1, other.elevation1, t) ?? elevation1,
      elevation2:
          BoxShadow.lerpList(elevation2, other.elevation2, t) ?? elevation2,
      mono:
          TextStyle.lerp(mono, other.mono, t) ?? (t < 0.5 ? mono : other.mono),
      monoSmall:
          TextStyle.lerp(monoSmall, other.monoSmall, t) ??
          (t < 0.5 ? monoSmall : other.monoSmall),
      tabular:
          TextStyle.lerp(tabular, other.tabular, t) ??
          (t < 0.5 ? tabular : other.tabular),
    );
  }
}
