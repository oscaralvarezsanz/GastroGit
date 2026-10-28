import 'package:flutter/material.dart';

/// Typography scale, font families, and monospace styles (ADR-017 §4).
abstract final class GastroTypography {
  static const String fontFamilyFraunces = 'Fraunces';
  static const String fontFamilyInter = 'Inter';
  static const String fontFamilyJetBrainsMono = 'JetBrainsMono';

  /// Monospace body style (JetBrains Mono 500, 13/20).
  static const TextStyle mono = TextStyle(
    fontFamily: fontFamilyJetBrainsMono,
    fontWeight: FontWeight.w500,
    fontSize: 13,
    height: 20 / 13,
  );

  /// Monospace small style (JetBrains Mono 500, 12/16).
  static const TextStyle monoSmall = TextStyle(
    fontFamily: fontFamilyJetBrainsMono,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 16 / 12,
  );

  /// Builds a [TextTheme] strictly conforming to ADR-017 §4 scale.
  static TextTheme textTheme(ColorScheme scheme) {
    final color = scheme.onSurface;

    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 40,
        height: 48 / 40,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 40),
        ],
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 36,
        height: 44 / 36,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 36),
        ],
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 40 / 32,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 32),
        ],
      ),
      headlineLarge: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 40 / 32,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 32),
        ],
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 26,
        height: 32 / 26,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 26),
        ],
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamilyFraunces,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 30 / 24,
        letterSpacing: -0.5,
        color: color,
        fontVariations: const [
          FontVariation('wght', 600),
          FontVariation('opsz', 24),
        ],
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        height: 28 / 20,
        letterSpacing: 0,
        color: color,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0,
        color: color,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        color: color,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 24 / 16,
        letterSpacing: 0.1,
        color: color,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: color,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.1,
        color: color,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w500,
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0.2,
        color: color,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w500,
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0.2,
        color: color,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamilyInter,
        fontWeight: FontWeight.w500,
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color,
      ),
    );
  }

  /// BodyMedium with tabular figures enabled for quantities and numbers.
  static TextStyle tabular(TextStyle bodyMedium) {
    return bodyMedium.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
