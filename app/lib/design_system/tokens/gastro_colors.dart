import 'package:flutter/material.dart';

/// An immutable set of colors representing a GastroGit palette (ADR-017 §3).
class GastroColorPalette {
  const GastroColorPalette({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.onTertiary,
    required this.error,
    required this.onError,
    required this.lanes,
  });

  /// Paper (light) / Cast Iron (dark)
  final Color background;

  /// Plate (light / dark)
  final Color surface;

  /// Parchment (light) / Ember (dark)
  final Color surfaceVariant;

  /// Ink (light) / Cream Ink (dark)
  final Color onSurface;

  /// Ink 60 (light) / Muted Ink (dark)
  final Color onSurfaceVariant;

  /// Crust (light / dark)
  final Color outline;

  /// Decorative outline / divider (light `#D9CFC0`, dark `#3A342B`)
  final Color outlineVariant;

  /// Tomato
  final Color primary;

  /// White (light) / Dark Tomato (dark)
  final Color onPrimary;

  /// Basil
  final Color secondary;

  /// White (light) / Dark Basil (dark)
  final Color onSecondary;

  /// Saffron
  final Color tertiary;

  /// Ink (light / dark)
  final Color onTertiary;

  /// Beet
  final Color error;

  /// White (light) / Dark Beet (dark)
  final Color onError;

  /// Six branch lane colors in assignment order
  final List<Color> lanes;

  /// Returns the lane color for [index], cycling with index % 6.
  Color laneAt(int index) {
    final normalized = (index % lanes.length + lanes.length) % lanes.length;
    return lanes[normalized];
  }

  /// Builds a complete Material 3 [ColorScheme] from this palette.
  ColorScheme toColorScheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    // Containers blended at 14% over surface
    final primaryContainer = Color.alphaBlend(
      primary.withValues(alpha: 0.14),
      surface,
    );
    final secondaryContainer = Color.alphaBlend(
      secondary.withValues(alpha: 0.14),
      surface,
    );
    final tertiaryContainer = Color.alphaBlend(
      tertiary.withValues(alpha: 0.14),
      surface,
    );
    final errorContainer = Color.alphaBlend(
      error.withValues(alpha: 0.14),
      surface,
    );

    // On-containers darkened (light) or lightened (dark) for WCAG AA >= 4.5:1
    final onPrimaryContainer = isLight
        ? const Color(0xFF521106)
        : const Color(0xFFFFD5CC);
    final onSecondaryContainer = isLight
        ? const Color(0xFF0F3216)
        : const Color(0xFFCEF5D3);
    final onTertiaryContainer = isLight
        ? const Color(0xFF473300)
        : const Color(0xFFFFE8B2);
    final onErrorContainer = isLight
        ? const Color(0xFF4A0A1C)
        : const Color(0xFFFFD2DC);

    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      surfaceVariant: surfaceVariant,
      onSurface: onSurface,
      surfaceContainerLowest: surface,
      surfaceContainerLow: background,
      surfaceContainer: surfaceVariant,
      surfaceContainerHigh: Color.lerp(surfaceVariant, onSurface, 0.04)!,
      surfaceContainerHighest: Color.lerp(surfaceVariant, onSurface, 0.08)!,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      inverseSurface: onSurface,
      onInverseSurface: background,
      inversePrimary: isLight
          ? GastroColors.dark.primary
          : GastroColors.light.primary,
    );
  }
}

/// Raw color palette definitions for GastroGit (ADR-017 §3).
abstract final class GastroColors {
  /// Light mode palette ("kitchen paper & fresh ingredients")
  static const GastroColorPalette light = GastroColorPalette(
    background: Color(0xFFFBF7F0), // Paper
    surface: Color(0xFFFFFFFF), // Plate
    surfaceVariant: Color(0xFFF2EBDF), // Parchment
    onSurface: Color(0xFF1F1B16), // Ink
    onSurfaceVariant: Color(0xFF5E554A), // Ink 60
    outline: Color(0xFF8F8576), // Crust
    outlineVariant: Color(0xFFD9CFC0), // Decorative Crust Light
    primary: Color(0xFFB8321C), // Tomato
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF2F6B3A), // Basil
    onSecondary: Color(0xFFFFFFFF),
    tertiary: Color(0xFFE0A526), // Saffron
    onTertiary: Color(0xFF1F1B16),
    error: Color(0xFF8E1B3A), // Beet
    onError: Color(0xFFFFFFFF),
    lanes: [
      Color(0xFFB8321C), // Tomato
      Color(0xFF2F6B3A), // Basil
      Color(0xFFA86F00), // Saffron Deep (accessible >= 3.0:1 on Paper)
      Color(0xFF6B4C9A), // Plum
      Color(0xFF1F6F8B), // Ocean
      Color(0xFFC25E00), // Paprika
    ],
  );

  /// Dark mode palette ("cast iron & kitchen fire")
  static const GastroColorPalette dark = GastroColorPalette(
    background: Color(0xFF17140F), // Cast Iron
    surface: Color(0xFF211D17), // Plate Dark
    surfaceVariant: Color(0xFF2C2720), // Ember
    onSurface: Color(0xFFF3EDE3), // Ink Dark
    onSurfaceVariant: Color(0xFFB7AC9C), // Muted Ink Dark
    outline: Color(0xFF7A7062), // Crust Dark
    outlineVariant: Color(0xFF3A342B), // Decorative Crust Dark
    primary: Color(0xFFFF8A70), // Tomato Light
    onPrimary: Color(0xFF3B0A02),
    secondary: Color(0xFF8FCB97), // Basil Light
    onSecondary: Color(0xFF0B2410),
    tertiary: Color(0xFFF2C14E), // Saffron Light
    onTertiary: Color(0xFF1F1B16),
    error: Color(0xFFFF8FA8), // Beet Light
    onError: Color(0xFF3B0712),
    lanes: [
      Color(0xFFFF8A70),
      Color(0xFF8FCB97),
      Color(0xFFF2C14E),
      Color(0xFFC3A8EB),
      Color(0xFF7CC6DE),
      Color(0xFFFFB27A),
    ],
  );
}
