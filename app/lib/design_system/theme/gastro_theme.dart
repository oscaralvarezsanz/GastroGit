import 'package:flutter/material.dart';
import '../tokens/gastro_colors.dart';
import '../tokens/gastro_radius.dart';
import '../tokens/gastro_spacing.dart';
import '../tokens/gastro_typography.dart';
import 'gastro_tokens.dart';

/// Builds complete, on-brand Material 3 [ThemeData] for Light and Dark modes
/// (ADR-017, Task 02 §4.4).
abstract final class GastroTheme {
  /// Builds the light [ThemeData] for GastroGit.
  static ThemeData light() {
    return _buildTheme(
      palette: GastroColors.light,
      brightness: Brightness.light,
    );
  }

  /// Builds the dark [ThemeData] for GastroGit.
  static ThemeData dark() {
    return _buildTheme(palette: GastroColors.dark, brightness: Brightness.dark);
  }

  static ThemeData _buildTheme({
    required GastroColorPalette palette,
    required Brightness brightness,
  }) {
    final scheme = palette.toColorScheme(brightness);
    final textTheme = GastroTypography.textTheme(scheme);
    final tokens = brightness == Brightness.light
        ? GastroTokens.light(textTheme)
        : GastroTokens.dark(textTheme);

    final spacing = GastroSpacing.standard;
    final radius = GastroRadius.standard;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: palette.background,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: palette.primary.withValues(alpha: 0.12),
      hoverColor: palette.primary.withValues(alpha: 0.08),
      extensions: <ThemeExtension<dynamic>>[tokens],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius.mdBorder),
          minimumSize: const Size(0, 48),
          textStyle: textTheme.labelLarge,
          padding: EdgeInsets.symmetric(horizontal: spacing.xl),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: scheme.outline, width: 1),
          shape: RoundedRectangleBorder(borderRadius: radius.mdBorder),
          minimumSize: const Size(0, 48),
          textStyle: textTheme.labelLarge,
          padding: EdgeInsets.symmetric(horizontal: spacing.xl),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          shape: RoundedRectangleBorder(borderRadius: radius.mdBorder),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        border: OutlineInputBorder(
          borderRadius: radius.smBorder,
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius.smBorder,
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius.smBorder,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius.smBorder,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius.smBorder,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.md,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius.mdBorder,
          side: BorderSide(color: palette.outlineVariant, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: radius.smBorder),
        labelStyle: textTheme.labelLarge,
        backgroundColor: palette.surfaceVariant,
        selectedColor: scheme.primaryContainer,
        side: BorderSide.none,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onPrimaryContainer);
          }
          return null;
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelLarge;
          }
          return textTheme.labelSmall;
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: palette.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        selectedLabelTextStyle: textTheme.labelLarge,
        unselectedLabelTextStyle: textTheme.labelSmall,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: radius.lgBorder),
        elevation: 2,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: radius.lgTopBorder),
        elevation: 2,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radius.mdBorder),
      ),
      dividerTheme: DividerThemeData(
        color: palette.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(
          bottom: BorderSide(color: palette.outlineVariant, width: 1),
        ),
        titleTextStyle: textTheme.headlineMedium?.copyWith(
          color: palette.onSurface,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
