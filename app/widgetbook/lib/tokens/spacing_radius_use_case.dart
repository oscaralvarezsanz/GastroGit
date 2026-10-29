import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Spacing & Radius',
  type: SpacingRadiusView,
  path: '[Tokens]',
)
Widget spacingRadiusUseCase(BuildContext context) {
  return const SpacingRadiusView();
}

class SpacingRadiusView extends StatelessWidget {
  const SpacingRadiusView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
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
      ('sm', radius.sm, 'Chips, inputs, small tags'),
      ('md', radius.md, 'Cards, buttons, notifications'),
      ('lg', radius.lg, 'Bottom sheets, modal dialogs'),
      ('pill', radius.pill, 'Pill buttons, badges, round avatars'),
    ];

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '4-Point Spacing Scale (ADR-017 §7)',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Consistent rhythm derived from a 4-point baseline grid.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            Container(
              padding: EdgeInsets.all(spacing.md),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(radius.md),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Column(
                children: [
                  for (final (name, val) in spacings)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spacing.xs),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Text(
                              name,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 50,
                            child: Text(
                              '${val.toInt()} dp',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                height: 16,
                                width: val * 4,
                                decoration: BoxDecoration(
                                  color: cs.primary.withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(
                                    radius.sm,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: spacing.xl),
            Text(
              'Corner Radius Scale',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Smooth organic geometry reflecting kitchen craftsmanship.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            Wrap(
              spacing: spacing.md,
              runSpacing: spacing.md,
              children: [
                for (final (name, val, desc) in radii)
                  Container(
                    width: 160,
                    height: 120,
                    padding: EdgeInsets.all(spacing.md),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(val),
                      border: Border.all(color: cs.primary, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$name (${val == 999 ? "∞" : val.toInt()} dp)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          desc,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
