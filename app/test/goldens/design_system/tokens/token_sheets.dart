import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';

/// Helper to convert a Color to a hex string like #RRGGBB.
String colorToHex(Color color) {
  final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
  final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
  final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
}

/// Renders color swatches with name, hex, and contrast ratio against background.
class ColorPaletteSheet extends StatelessWidget {
  const ColorPaletteSheet({super.key});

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

    return Container(
      padding: EdgeInsets.all(spacing.md),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Color Palette',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.sm),
          for (final (name, color, onColor) in swatches)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.xxs),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(radius.sm),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                  ),
                  SizedBox(width: spacing.sm),
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    colorToHex(color),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: GastroTypography.fontFamilyJetBrainsMono,
                    ),
                  ),
                  SizedBox(width: spacing.sm),
                  Text(
                    '${contrastRatio(color, bg).toStringAsFixed(1)}:1',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders the typography scale with sample text "Carbonara clásica — 320 g spaghetti".
class TypographySheet extends StatelessWidget {
  const TypographySheet({super.key});

  static const sampleText = 'Carbonara clásica — 320 g spaghetti';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final spacing = context.tokens.spacing;
    final mono = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: GastroTypography.fontFamilyJetBrainsMono,
    );

    final styles = [
      ('Display Large', theme.textTheme.displayLarge),
      ('Headline Large', theme.textTheme.headlineLarge),
      ('Title Large', theme.textTheme.titleLarge),
      ('Body Large', theme.textTheme.bodyLarge),
      ('Body Medium', theme.textTheme.bodyMedium),
      ('Label Large', theme.textTheme.labelLarge),
      ('Code / Mono', mono),
    ];

    return Container(
      padding: EdgeInsets.all(spacing.md),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Typography Scale',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.sm),
          for (final (label, style) in styles)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label (${style?.fontSize?.toInt()}px)',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: spacing.xxs),
                  Text(
                    sampleText,
                    style: style,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders spacing rulers and radius samples.
class SpacingRadiusSheet extends StatelessWidget {
  const SpacingRadiusSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final primary = theme.colorScheme.primary;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final spacings = [
      ('xxs', spacing.xxs),
      ('xs', spacing.xs),
      ('sm', spacing.sm),
      ('md', spacing.md),
      ('lg', spacing.lg),
      ('xl', spacing.xl),
      ('xxl', spacing.xxl),
      ('xxxl', spacing.xxxl),
      ('huge', spacing.huge),
    ];

    final radii = [
      ('sm', radius.sm),
      ('md', radius.md),
      ('lg', radius.lg),
      ('pill', radius.pill),
    ];

    return Container(
      padding: EdgeInsets.all(spacing.md),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Spacing Rulers',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.sm),
          for (final (name, val) in spacings)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(
                      '$name (${val.toInt()})',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Container(
                    height: 12,
                    width: val * 3,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: spacing.md),
          Text(
            'Radius Shapes',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.sm),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: [
              for (final (name, r) in radii)
                Container(
                  width: 56,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(r),
                    border: Border.all(color: primary),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Renders cards showing elevations 0 through 2.
class ElevationSheet extends StatelessWidget {
  const ElevationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = theme.scaffoldBackgroundColor;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final elevationItems = [
      ('Level 0 (Flat)', GastroElevation.level0),
      (
        'Level 1 (Subtle)',
        isDark ? GastroElevation.darkLevel1 : GastroElevation.lightLevel1,
      ),
      (
        'Level 2 (Prominent)',
        isDark ? GastroElevation.darkLevel2 : GastroElevation.lightLevel2,
      ),
    ];

    return Container(
      padding: EdgeInsets.all(spacing.md),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Elevation Cards',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.md),
          for (final (label, shadow) in elevationItems)
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(spacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(radius.md),
                  boxShadow: shadow,
                  border: shadow.isEmpty
                      ? Border.all(color: theme.colorScheme.outlineVariant)
                      : null,
                ),
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Renders the 6 branch lane colors as short Git graph lines with nodes.
class BranchLaneColorsSheet extends StatelessWidget {
  const BranchLaneColorsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final lanes = context.tokens.lanes;
    final spacing = context.tokens.spacing;

    final laneNames = [
      'Lane 0 (Tomato)',
      'Lane 1 (Basil)',
      'Lane 2 (Saffron)',
      'Lane 3 (Plum)',
      'Lane 4 (Ocean)',
      'Lane 5 (Paprika)',
    ];

    return Container(
      padding: EdgeInsets.all(spacing.md),
      color: bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Branch Lane Colors',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: spacing.md),
          for (var i = 0; i < 6; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.xxs),
              child: Row(
                children: [
                  CustomPaint(
                    size: const Size(60, 20),
                    painter: _LaneGraphPainter(laneColor: lanes[i]),
                  ),
                  SizedBox(width: spacing.sm),
                  Text(
                    laneNames[i],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    colorToHex(lanes[i]),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: GastroTypography.fontFamilyJetBrainsMono,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LaneGraphPainter extends CustomPainter {
  const _LaneGraphPainter({required this.laneColor});

  final Color laneColor;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = laneColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final nodePaint = Paint()
      ..color = laneColor
      ..style = PaintingStyle.fill;

    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    canvas.drawCircle(Offset(size.width / 2, y), 5, nodePaint);
  }

  @override
  bool shouldRepaint(covariant _LaneGraphPainter oldDelegate) =>
      oldDelegate.laneColor != laneColor;
}
