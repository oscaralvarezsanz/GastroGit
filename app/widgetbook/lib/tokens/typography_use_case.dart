import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Typography Scale',
  type: TypographyView,
  path: '[Tokens]',
)
Widget typographyUseCase(BuildContext context) {
  return const TypographyView();
}

class TypographyView extends StatelessWidget {
  const TypographyView({super.key});

  static const sampleText = 'Carbonara clásica — 320 g spaghetti';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;

    final styles = [
      (
        'Display Large',
        'Fraunces 600',
        40.0,
        48.0,
        theme.textTheme.displayLarge,
      ),
      (
        'Display Medium',
        'Fraunces 600',
        36.0,
        44.0,
        theme.textTheme.displayMedium,
      ),
      (
        'Display Small',
        'Fraunces 600',
        32.0,
        40.0,
        theme.textTheme.displaySmall,
      ),
      (
        'Headline Large',
        'Fraunces 600',
        28.0,
        36.0,
        theme.textTheme.headlineLarge,
      ),
      (
        'Headline Medium',
        'Fraunces 600',
        24.0,
        32.0,
        theme.textTheme.headlineMedium,
      ),
      (
        'Headline Small',
        'Fraunces 600',
        20.0,
        28.0,
        theme.textTheme.headlineSmall,
      ),
      ('Title Large', 'Inter 600', 18.0, 24.0, theme.textTheme.titleLarge),
      ('Title Medium', 'Inter 600', 16.0, 22.0, theme.textTheme.titleMedium),
      ('Title Small', 'Inter 600', 14.0, 20.0, theme.textTheme.titleSmall),
      ('Body Large', 'Inter 400', 16.0, 24.0, theme.textTheme.bodyLarge),
      ('Body Medium', 'Inter 400', 14.0, 20.0, theme.textTheme.bodyMedium),
      ('Body Small', 'Inter 400', 12.0, 16.0, theme.textTheme.bodySmall),
      ('Label Large', 'Inter 500', 14.0, 20.0, theme.textTheme.labelLarge),
      ('Label Medium', 'Inter 500', 12.0, 16.0, theme.textTheme.labelMedium),
      ('Label Small', 'Inter 500', 11.0, 14.0, theme.textTheme.labelSmall),
      (
        'Code / Monospace',
        'JetBrains Mono 500',
        13.0,
        20.0,
        theme.textTheme.bodyMedium?.copyWith(
          fontFamily: GastroTypography.fontFamilyJetBrainsMono,
        ),
      ),
      (
        'Code Small',
        'JetBrains Mono 500',
        12.0,
        16.0,
        theme.textTheme.bodySmall?.copyWith(
          fontFamily: GastroTypography.fontFamilyJetBrainsMono,
        ),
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
              'Typography Scale (ADR-017 §4)',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Editorial display serif (Fraunces), clean interface sans (Inter), and technical tabular monospace (JetBrains Mono).',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.lg),
            for (final (name, font, size, lineH, style) in styles)
              Container(
                margin: EdgeInsets.only(bottom: spacing.md),
                padding: EdgeInsets.all(spacing.md),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(radius.md),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                        SizedBox(width: spacing.sm),
                        Text(
                          '$font · ${size.toInt()} / ${lineH.toInt()} px',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      sampleText,
                      style: style,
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
