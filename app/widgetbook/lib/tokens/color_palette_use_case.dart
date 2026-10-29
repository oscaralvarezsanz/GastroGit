import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Color Palette',
  type: ColorPaletteView,
  path: '[Tokens]',
)
Widget colorPaletteUseCase(BuildContext context) {
  return const ColorPaletteView();
}

class ColorPaletteView extends StatelessWidget {
  const ColorPaletteView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final swatches = [
      ('Background', bg, cs.onSurface),
      ('Surface', cs.surface, cs.onSurface),
      ('Surface Variant', cs.surfaceContainerHighest, cs.onSurfaceVariant),
      ('Primary', cs.primary, cs.onPrimary),
      ('Secondary', cs.secondary, cs.onSecondary),
      ('Tertiary', cs.tertiary, cs.onTertiary),
      ('Error', cs.error, cs.onError),
      ('Outline', cs.outline, cs.surface),
      ('Outline Variant', cs.outlineVariant, cs.onSurface),
    ];

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Color Palette (${theme.brightness.name.toUpperCase()})',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'GastroGit brand colors with WCAG 2.1 AA contrast ratios calculated against the background canvas.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            for (final (name, color, onColor) in swatches)
              Card(
                margin: EdgeInsets.only(bottom: spacing.sm),
                elevation: 0,
                color: cs.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(radius.md),
                  side: BorderSide(color: cs.outlineVariant),
                ),
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(radius.sm),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              _colorToHex(color),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontFamily:
                                    GastroTypography.fontFamilyJetBrainsMono,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Contrast vs BG',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: spacing.xxs),
                          Text(
                            '${contrastRatio(color, bg).toStringAsFixed(1)}:1',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: contrastRatio(color, bg) >= 4.5
                                  ? cs.secondary
                                  : cs.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _colorToHex(Color color) {
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
  }
}
