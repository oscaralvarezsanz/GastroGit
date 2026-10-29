import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/tokens/gastro_colors.dart';
import 'package:gastrogit/design_system/tokens/gastro_contrast.dart';

void main() {
  group('GastroColors exact ADR-017 values', () {
    test('Light palette exact values', () {
      final p = GastroColors.light;
      expect(p.background, const Color(0xFFFBF7F0));
      expect(p.surface, const Color(0xFFFFFFFF));
      expect(p.surfaceVariant, const Color(0xFFF2EBDF));
      expect(p.onSurface, const Color(0xFF1F1B16));
      expect(p.onSurfaceVariant, const Color(0xFF5E554A));
      expect(p.outline, const Color(0xFF8F8576));
      expect(p.outlineVariant, const Color(0xFFD9CFC0));
      expect(p.primary, const Color(0xFFB8321C));
      expect(p.onPrimary, const Color(0xFFFFFFFF));
      expect(p.secondary, const Color(0xFF2F6B3A));
      expect(p.onSecondary, const Color(0xFFFFFFFF));
      expect(p.tertiary, const Color(0xFFE0A526));
      expect(p.onTertiary, const Color(0xFF1F1B16));
      expect(p.error, const Color(0xFF8E1B3A));
      expect(p.onError, const Color(0xFFFFFFFF));
    });

    test('Dark palette exact values', () {
      final p = GastroColors.dark;
      expect(p.background, const Color(0xFF17140F));
      expect(p.surface, const Color(0xFF211D17));
      expect(p.surfaceVariant, const Color(0xFF2C2720));
      expect(p.onSurface, const Color(0xFFF3EDE3));
      expect(p.onSurfaceVariant, const Color(0xFFB7AC9C));
      expect(p.outline, const Color(0xFF7A7062));
      expect(p.outlineVariant, const Color(0xFF3A342B));
      expect(p.primary, const Color(0xFFFF8A70));
      expect(p.onPrimary, const Color(0xFF3B0A02));
      expect(p.secondary, const Color(0xFF8FCB97));
      expect(p.onSecondary, const Color(0xFF0B2410));
      expect(p.tertiary, const Color(0xFFF2C14E));
      expect(p.onTertiary, const Color(0xFF1F1B16));
      expect(p.error, const Color(0xFFFF8FA8));
      expect(p.onError, const Color(0xFF3B0712));
    });

    test('Branch lane exact colours and cycling', () {
      final lightLanes = GastroColors.light.lanes;
      expect(lightLanes, const [
        Color(0xFFB8321C), // Tomato
        Color(0xFF2F6B3A), // Basil
        Color(0xFFA86F00), // Saffron Deep
        Color(0xFF6B4C9A), // Plum
        Color(0xFF1F6F8B), // Ocean
        Color(0xFFC25E00), // Paprika
      ]);

      final darkLanes = GastroColors.dark.lanes;
      expect(darkLanes, const [
        Color(0xFFFF8A70),
        Color(0xFF8FCB97),
        Color(0xFFF2C14E),
        Color(0xFFC3A8EB),
        Color(0xFF7CC6DE),
        Color(0xFFFFB27A),
      ]);

      // Cycling check
      for (int i = 0; i < 18; i++) {
        expect(GastroColors.light.laneAt(i), lightLanes[i % 6]);
        expect(GastroColors.dark.laneAt(i), darkLanes[i % 6]);
      }
      // Negative index check
      expect(GastroColors.light.laneAt(-1), lightLanes[5]);
      expect(GastroColors.light.laneAt(-6), lightLanes[0]);
    });
  });

  group('WCAG AA Contrast assertions', () {
    void verifyPaletteContrast(GastroColorPalette p, String label) {
      final scheme = p.toColorScheme(
        p == GastroColors.light ? Brightness.light : Brightness.dark,
      );

      // onSurface / background >= 4.5
      expect(
        contrastRatio(p.onSurface, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$label onSurface / background',
      );

      // onSurfaceVariant / background >= 4.5
      expect(
        contrastRatio(p.onSurfaceVariant, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$label onSurfaceVariant / background',
      );

      // onSurfaceVariant / surfaceVariant >= 4.5
      expect(
        contrastRatio(p.onSurfaceVariant, p.surfaceVariant),
        greaterThanOrEqualTo(4.5),
        reason: '$label onSurfaceVariant / surfaceVariant',
      );

      // onPrimary / primary >= 4.5
      expect(
        contrastRatio(p.onPrimary, p.primary),
        greaterThanOrEqualTo(4.5),
        reason: '$label onPrimary / primary',
      );

      // primary / background >= 4.5
      expect(
        contrastRatio(p.primary, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$label primary / background',
      );

      // onSecondary / secondary >= 4.5
      expect(
        contrastRatio(p.onSecondary, p.secondary),
        greaterThanOrEqualTo(4.5),
        reason: '$label onSecondary / secondary',
      );

      // secondary / background >= 4.5
      expect(
        contrastRatio(p.secondary, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$label secondary / background',
      );

      // onTertiary / tertiary >= 4.5
      expect(
        contrastRatio(p.onTertiary, p.tertiary),
        greaterThanOrEqualTo(4.5),
        reason: '$label onTertiary / tertiary',
      );

      // error / background >= 4.5
      expect(
        contrastRatio(p.error, p.background),
        greaterThanOrEqualTo(4.5),
        reason: '$label error / background',
      );

      // onError / error >= 4.5
      expect(
        contrastRatio(p.onError, p.error),
        greaterThanOrEqualTo(4.5),
        reason: '$label onError / error',
      );

      // Containers: onXContainer / xContainer >= 4.5
      expect(
        contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
        greaterThanOrEqualTo(4.5),
        reason: '$label onPrimaryContainer / primaryContainer',
      );

      expect(
        contrastRatio(scheme.onSecondaryContainer, scheme.secondaryContainer),
        greaterThanOrEqualTo(4.5),
        reason: '$label onSecondaryContainer / secondaryContainer',
      );

      expect(
        contrastRatio(scheme.onTertiaryContainer, scheme.tertiaryContainer),
        greaterThanOrEqualTo(4.5),
        reason: '$label onTertiaryContainer / tertiaryContainer',
      );

      expect(
        contrastRatio(scheme.onErrorContainer, scheme.errorContainer),
        greaterThanOrEqualTo(4.5),
        reason: '$label onErrorContainer / errorContainer',
      );

      // outline / background >= 3.0 (graphical element)
      expect(
        contrastRatio(p.outline, p.background),
        greaterThanOrEqualTo(3.0),
        reason: '$label outline / background',
      );

      // every lane colour vs background >= 3.0 (graphical element)
      for (int i = 0; i < p.lanes.length; i++) {
        expect(
          contrastRatio(p.lanes[i], p.background),
          greaterThanOrEqualTo(3.0),
          reason: '$label lane $i vs background',
        );
      }
    }

    test('Light theme passes all WCAG contrast requirements', () {
      verifyPaletteContrast(GastroColors.light, 'Light');
    });

    test('Dark theme passes all WCAG contrast requirements', () {
      verifyPaletteContrast(GastroColors.dark, 'Dark');
    });
  });
}
