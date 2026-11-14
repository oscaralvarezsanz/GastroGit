import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/theme/accent_indicator_border.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/design_system/theme/gastro_tokens.dart';
import 'package:gastrogit/design_system/tokens/gastro_colors.dart';
import 'package:gastrogit/design_system/tokens/gastro_radius.dart';

void main() {
  group('GastroTheme', () {
    test('light theme has correct foundational properties', () {
      final theme = GastroTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, GastroColors.light.background);

      final tokens = theme.extension<GastroTokens>();
      expect(tokens, isNotNull);
      expect(tokens!.lanes, GastroColors.light.lanes);
      expect(tokens.success, GastroColors.light.secondary);
      expect(tokens.warning, GastroColors.light.tertiary);
      expect(tokens.addition, GastroColors.light.secondary);
      expect(tokens.removal, GastroColors.light.primary);

      expect(theme.textTheme.displayLarge?.fontFamily, 'Fraunces');
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    });

    test('dark theme has correct foundational properties', () {
      final theme = GastroTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, GastroColors.dark.background);

      final tokens = theme.extension<GastroTokens>();
      expect(tokens, isNotNull);
      expect(tokens!.lanes, GastroColors.dark.lanes);
      expect(tokens.success, GastroColors.dark.secondary);
      expect(tokens.warning, GastroColors.dark.tertiary);
      expect(tokens.addition, GastroColors.dark.secondary);
      expect(tokens.removal, GastroColors.dark.primary);

      expect(theme.textTheme.displayLarge?.fontFamily, 'Fraunces');
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
    });

    test('GastroTokens.lerp at t=0 and t=1 returns exact endpoints', () {
      final lightTokens = GastroTheme.light().extension<GastroTokens>()!;
      final darkTokens = GastroTheme.dark().extension<GastroTokens>()!;

      final lerp0 = lightTokens.lerp(darkTokens, 0.0);
      expect(identical(lerp0, lightTokens) || lerp0 == lightTokens, isTrue);
      expect(lerp0.success, lightTokens.success);
      expect(lerp0.lanes, lightTokens.lanes);

      final lerp1 = lightTokens.lerp(darkTokens, 1.0);
      expect(identical(lerp1, darkTokens) || lerp1 == darkTokens, isTrue);
      expect(lerp1.success, darkTokens.success);
      expect(lerp1.lanes, darkTokens.lanes);

      final lerpHalf = lightTokens.lerp(darkTokens, 0.5);
      expect(
        lerpHalf.success,
        Color.lerp(lightTokens.success, darkTokens.success, 0.5),
      );
    });

    test('Component themes are configured per ADR-017 / Task 02', () {
      final theme = GastroTheme.light();
      final colors = theme.colorScheme;

      // Buttons
      final filledBtn = theme.filledButtonTheme.style;
      expect(filledBtn, isNotNull);
      final outlinedBtn = theme.outlinedButtonTheme.style;
      expect(outlinedBtn, isNotNull);
      final textBtn = theme.textButtonTheme.style;
      expect(textBtn, isNotNull);

      // Card
      expect(theme.cardTheme.color, colors.surface);
      expect(theme.cardTheme.elevation, 0.0);
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      expect(
        theme.cardTheme.shape,
        RoundedRectangleBorder(
          borderRadius: GastroRadius.standard.mdBorder,
          side: BorderSide(color: GastroColors.light.outlineVariant, width: 1),
        ),
      );

      // Chip
      expect(theme.chipTheme.backgroundColor, colors.surfaceVariant);
      expect(theme.chipTheme.selectedColor, colors.primaryContainer);
      expect(
        theme.chipTheme.shape,
        RoundedRectangleBorder(borderRadius: GastroRadius.standard.smBorder),
      );

      // Navigation
      expect(theme.navigationBarTheme.backgroundColor, colors.surface);
      expect(theme.navigationBarTheme.indicatorColor, colors.primaryContainer);
      expect(theme.navigationRailTheme.backgroundColor, colors.surface);
      expect(theme.navigationRailTheme.indicatorColor, colors.primaryContainer);
      expect(theme.navigationBarTheme.elevation, 0.0);
      expect(theme.navigationBarTheme.surfaceTintColor, Colors.transparent);
      expect(theme.navigationRailTheme.elevation, 0.0);
      for (final shape in [
        theme.navigationBarTheme.indicatorShape,
        theme.navigationRailTheme.indicatorShape,
      ]) {
        expect(shape, isA<RoundedRectangleBorder>());
        final rounded = shape! as RoundedRectangleBorder;
        expect(rounded.borderRadius, GastroRadius.standard.mdBorder);
        expect(rounded.side, BorderSide.none);
      }
      expect(
        (theme.navigationRailTheme.indicatorShape! as AccentIndicatorBorder)
            .accentColor,
        colors.primary,
      );
      expect(
        theme.navigationRailTheme.selectedIconTheme?.color,
        colors.primary,
      );
      expect(
        theme.navigationRailTheme.unselectedIconTheme?.color,
        colors.onSurfaceVariant,
      );
      expect(
        theme.navigationBarTheme.iconTheme?.resolve({
          WidgetState.selected,
        })?.color,
        colors.primary,
      );
      expect(
        theme.navigationBarTheme.iconTheme?.resolve({})?.color,
        colors.onSurfaceVariant,
      );

      // Dialog & BottomSheet
      expect(theme.dialogTheme.backgroundColor, colors.surface);
      expect(
        theme.dialogTheme.shape,
        RoundedRectangleBorder(borderRadius: GastroRadius.standard.lgBorder),
      );
      expect(theme.bottomSheetTheme.backgroundColor, colors.surface);
      expect(theme.bottomSheetTheme.showDragHandle, isTrue);

      // SnackBar
      expect(theme.snackBarTheme.backgroundColor, colors.inverseSurface);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);

      // Divider & AppBar
      expect(theme.dividerTheme.color, GastroColors.light.outlineVariant);
      expect(theme.appBarTheme.backgroundColor, GastroColors.light.background);
      expect(theme.appBarTheme.elevation, 0.0);

      // Interaction colors
      expect(theme.focusColor, colors.primary.withValues(alpha: 0.12));
      expect(theme.hoverColor, colors.primary.withValues(alpha: 0.08));
    });
  });
}
