import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Elevation Levels',
  type: ElevationView,
  path: '[Tokens]',
)
Widget elevationUseCase(BuildContext context) {
  return const ElevationView();
}

class ElevationView extends StatelessWidget {
  const ElevationView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final isDark = theme.brightness == Brightness.dark;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final levels = [
      (
        'Level 0 — Flat',
        '0 dp elevation. Outlined border only. Used for standard in-page sections.',
        GastroElevation.level0,
      ),
      (
        'Level 1 — Subtle',
        isDark
            ? '8 dp blur, 2 y-offset (35% black). Used for resting cards and list tiles.'
            : '8 dp blur, 2 y-offset (8% ink). Used for resting cards and list tiles.',
        isDark ? GastroElevation.darkLevel1 : GastroElevation.lightLevel1,
      ),
      (
        'Level 2 — Prominent',
        isDark
            ? '24 dp blur, 8 y-offset (50% black). Used for floating menus, dropdowns, and active cards.'
            : '24 dp blur, 8 y-offset (12% ink). Used for floating menus, dropdowns, and active cards.',
        isDark ? GastroElevation.darkLevel2 : GastroElevation.lightLevel2,
      ),
    ];

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Elevation & Shadow System (ADR-017 §7)',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Warm optical shadows using ink-tinted alphas in light mode and deep pitch in dark mode.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            for (final (title, desc, shadows) in levels)
              Container(
                margin: EdgeInsets.only(bottom: spacing.lg),
                padding: EdgeInsets.all(spacing.lg),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(radius.md),
                  boxShadow: shadows,
                  border: shadows.isEmpty
                      ? Border.all(color: cs.outlineVariant)
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      desc,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
