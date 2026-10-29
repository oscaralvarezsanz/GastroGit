import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(
  name: 'Motion & Durations',
  type: MotionView,
  path: '[Tokens]',
)
Widget motionUseCase(BuildContext context) {
  return const MotionView();
}

class MotionView extends StatefulWidget {
  const MotionView({super.key});

  @override
  State<MotionView> createState() => _MotionViewState();
}

class _MotionViewState extends State<MotionView> {
  bool _toggled = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final motion = GastroMotion.of(context);
    final spacing = context.tokens.spacing;
    final radius = context.tokens.radius;
    final isReducedMotion = MediaQuery.of(context).disableAnimations;

    final motionDemos = [
      (
        'Fast Motion (150ms)',
        'Micro-interactions: buttons, icons, tooltips, checkboxes.',
        motion.fast,
        GastroMotion.standardEaseInOut,
        cs.primary,
      ),
      (
        'Medium Motion (250ms)',
        'Content choreography: cards, expansion panels, dialogs.',
        motion.medium,
        GastroMotion.standardEaseOut,
        cs.secondary,
      ),
      (
        'Slow Motion (400ms)',
        'Page transitions: full route changes, large modals, recipe diffs.',
        motion.slow,
        GastroMotion.standardEaseOut,
        cs.tertiary,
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
              'Motion & Durations (ADR-017 §7)',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'Purposeful, non-distracting motion with automatic zero-duration fallback when accessibleNavigation / disableAnimations is active.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.md),
            if (isReducedMotion)
              Container(
                padding: EdgeInsets.all(spacing.sm),
                margin: EdgeInsets.only(bottom: spacing.md),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(radius.sm),
                  border: Border.all(color: cs.outline),
                ),
                child: Row(
                  children: [
                    Icon(Icons.accessibility_new, color: cs.primary),
                    SizedBox(width: spacing.sm),
                    Text(
                      'Reduced motion mode active (durations resolved to 0ms).',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _toggled = !_toggled;
                });
              },
              icon: Icon(_toggled ? Icons.replay : Icons.play_arrow),
              label: Text(_toggled ? 'Reset Motion Demo' : 'Play Motion Demo'),
            ),
            SizedBox(height: spacing.lg),
            for (final (title, desc, duration, curve, color) in motionDemos)
              Container(
                margin: EdgeInsets.only(bottom: spacing.lg),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${duration.inMilliseconds}ms',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontFamily:
                                GastroTypography.fontFamilyJetBrainsMono,
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.xxs),
                    Text(
                      desc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final maxTrackWidth = constraints.maxWidth - 50;
                        return Stack(
                          children: [
                            Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(radius.sm),
                              ),
                            ),
                            AnimatedPositioned(
                              duration: duration,
                              curve: curve,
                              left: _toggled ? maxTrackWidth : 4,
                              top: 4,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius:
                                      BorderRadius.circular(radius.sm),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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
